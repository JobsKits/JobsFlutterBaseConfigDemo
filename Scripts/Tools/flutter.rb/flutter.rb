#!/usr/bin/env ruby
# frozen_string_literal: true

# Jobs 项目入口。按目标平台核验最新正式版，鸿蒙只切换本次 FVM 子进程。
# versions 只查远端。check 核对真实 SDK 和工程约束。其余命令只执行一次。
require 'digest'
require 'fileutils'
require 'json'
require 'open3'
require 'rubygems'
require 'tmpdir'
require 'uri'
require 'yaml'

module JobsFlutter
  extend self

  ROOT = File.expand_path('../../..', __dir__)
  ADAPTER = File.join(ROOT, 'Scripts/ScriptsByDevTools/Scripts/【MacOS】FlutterSDK命令适配.sh/【MacOS】FlutterSDK命令适配.sh')
  CPF = 'https://gitcode.com/CPF-Flutter/flutter_flutter.git'
  OFFICIAL = %r{\Ahttps://github\.com/flutter/flutter(?:\.git)?/?\z}
  TARGETS = %w[stable ios android macos windows linux web ohos].freeze
  TAG = /\A(\d+\.\d+\.\d+)[+-]ohos-(\d+\.\d+\.\d+)\z/
  SHA = /\A[0-9a-f]{40}\z/
  FLUTTER_BIN = Gem.win_platform? ? 'bin/flutter.bat' : 'bin/flutter'
  HARMONY_HOST = 'Scripts/Tools/HarmonyHost'
  USAGE = <<~HELP
    用法  ruby Scripts/Tools/flutter.rb/flutter.rb versions
          ruby Scripts/Tools/flutter.rb/flutter.rb run [--package Jobs…ByPub/example] -d <设备 ID>
          ruby Scripts/Tools/flutter.rb/flutter.rb build <hap|app|apk|ios|web|…>
          ruby Scripts/Tools/flutter.rb/flutter.rb <#{TARGETS.join('|')}> <check|sdk-path|launcher|Flutter 命令及参数>
          ruby Scripts/Tools/flutter.rb/flutter.rb <stable|ohos> --package <Jobs…ByPub[/example]> <命令及参数>
          ruby Scripts/Tools/flutter.rb/flutter.rb ohos --host <独立验收宿主目录> <命令及参数>
    默认检查最新正式版，缺失时准备 SDK。Ctrl+C 取消。不会执行 fvm global。
  HELP

  def terminal_status(code)
    return code unless $stderr.tty? && !ENV.key?('NO_COLOR') && ENV['PLAIN_OUTPUT'] != '1' &&
                       !['', 'dumb'].include?(ENV.fetch('TERM', '')) && !code.nil?

    "\e[#{code.zero? ? 32 : 31}m#{code}\e[0m"
  end

  def download_region
    return ENV['JOBS_DOWNLOAD_REGION'] if ENV.key?('JOBS_DOWNLOAD_REGION')

    text, status = Open3.capture2('curl', '-q', '-fsS', '--connect-timeout', '2', '--max-time', '3',
                                 '--max-filesize', '4096', 'https://www.cloudflare.com/cdn-cgi/trace', err: File::NULL)
    rows = text.lines.map(&:chomp).grep(/\Aloc=/)
    return 'unknown' unless status.success? && rows.size == 1 && rows.first.match?(/\Aloc=[A-Z]{2}\z/)

    rows.first.delete_prefix('loc=')
  end

  def capture(*args)
    output, status = Open3.capture2(*args)
    raise "#{args.first} 执行失败（#{terminal_status(status.exitstatus)}）" unless status.success?

    output.strip
  end

  def git(dir, *args)
    capture('git', '--no-optional-locks', '-C', dir, *args)
  end

  def run!(*args, dir: ROOT)
    return if system(*args, chdir: dir, out: :err)

    raise "#{args.first} 执行失败"
  end

  # 仅重试适配仓库和 SDK 自举中的网络故障。构建与运行由 exec 转交一次。
  def acquire(*args)
    delay = 2
    loop do
      tail = ''.b
      status = Open3.popen2e(*args) do |input, output, process|
        input.close
        until output.eof?
          data = output.readpartial(4096)
          $stderr.write(data)
          tail << data
          tail = tail.byteslice(-8192, 8192) if tail.bytesize > 8192
        end
        process.value
      end
      return if status.success?
      raise Interrupt if status.signaled? || [129, 130, 143].include?(status.exitstatus)
      unless tail.match?(/timed? out|connection (reset|refused)|could not resolve|early EOF|network is unreachable|HTTP (?:5\d\d|429)|unexpected disconnect/i)
        raise "获取 SDK 失败（#{terminal_status(status.exitstatus)}）"
      end
      warn "网络获取失败，#{delay} 秒后重试，Ctrl+C 取消"
      sleep delay
      delay = [delay * 2, 30].min
    end
  end

  # 每个响应独立校验，避免把镜像上的任意一条 stable 记录当作当前版本。
  def stable_release
    platform = Gem.win_platform? ? 'windows' : (RUBY_PLATFORM.include?('darwin') ? 'macos' : 'linux')
    arch = RUBY_PLATFORM.match?(/arm64|aarch64/) ? 'arm64' : 'x64'
    file = "releases_#{platform}.json"
    urls = [
      "https://storage.googleapis.com/flutter_infra_release/releases/#{file}",
      "https://www.googleapis.com/storage/v1/b/flutter_infra_release/o/releases%2F#{file}?alt=media"
    ]
    mirror = "https://storage.flutter-io.cn/flutter_infra_release/releases/#{file}"
    if ENV.key?('FLUTTER_STORAGE_BASE_URL')
      base = ENV.fetch('FLUTTER_STORAGE_BASE_URL')
      base = 'https://storage.googleapis.com' if base.empty?
      urls = ["#{base.chomp('/')}/flutter_infra_release/releases/#{file}"]
    else
      if download_region.upcase == 'CN'
        urls.unshift(mirror)
        warn '大陆出口，优先 Flutter 国内镜像'
      else
        warn '境外或地区未知，仅查询 Flutter 官方清单'
      end
    end
    urls.each do |url|
      json, status = Open3.capture2('curl', '-q', '-fsSL', '--proto', '=https', '--proto-redir', '=https',
                                    '--connect-timeout', '3', '--max-time', '8', '--max-filesize', '2097152',
                                    '--speed-limit', '32768', '--speed-time', '4', url, err: File::NULL)
      next unless status.success?

      data = JSON.parse(json)
      sha = data.dig('current_release', 'stable')
      next unless SHA.match?(sha.to_s)

      release = data.fetch('releases').find do |row|
        row['channel'] == 'stable' && row['hash'] == sha && row['dart_sdk_arch'] == arch &&
          /\A\d+\.\d+\.\d+\z/.match?(row['version'].to_s) && /\A\d+\.\d+\.\d+\z/.match?(row['dart_sdk_version'].to_s)
      end
      next unless release

      source = ENV.key?('FLUTTER_STORAGE_BASE_URL') ? '显式 SDK 源' : url
      warn "Flutter stable #{release['version']} · Dart #{release['dart_sdk_version']} · #{arch} · #{source}"
      warn "镜像发布时间 #{release['release_date']}，仅反映此镜像记录" if url == mirror
      return release
    rescue JSON::ParserError, KeyError, TypeError, NoMethodError
      next
    end
    raise '无法确认 Flutter 官方 stable，未使用过期缓存'
  end

  def ohos_release(ceiling)
    refs = capture('git', '-c', 'http.lowSpeedLimit=100', '-c', 'http.lowSpeedTime=20',
                   'ls-remote', '--tags', CPF, '*ohos*')
    tags = {}
    refs.each_line do |line|
      sha, ref = line.split
      next unless SHA.match?(sha.to_s) && ref&.start_with?('refs/tags/')

      tags[ref.delete_prefix('refs/tags/')] = sha
    end
    # 适配号即使出现在 + 后也要参与数字排序。只接受完整正式标签。
    tag = tags.keys.select do |name|
      match = TAG.match(name)
      match && Gem::Version.new(match[1]) <= Gem::Version.new(ceiling)
    end.max_by { |name| TAG.match(name).captures.map { |v| Gem::Version.new(v) } }
    raise "CPF-Flutter 没有基线不高于 #{ceiling} 的正式标签" unless tag

    commit = tags.fetch(tag + '^{}', tags.fetch(tag))
    warn "CPF-Flutter #{tag} · #{commit} · #{CPF}"
    [tag, commit]
  end

  def fvm_versions
    path = JSON.parse(capture('fvm', 'api', 'context', '--compress')).dig('context', 'versionsCachePath')
    raise '无法确定 FVM 缓存目录' unless path && File.absolute_path(path) == path.tr('\\', '/')

    File.absolute_path(path)
  end

  def prepare(*args)
    command = RUBY_PLATFORM.include?('darwin') ? ['/bin/sh', ADAPTER, *args] : args
    Dir.mktmpdir('jobs-flutter-') { |dir| run!(*command, dir: dir) }
  end

  def stable_sdk(release)
    sdk = File.join(fvm_versions, 'stable')
    link = File.join(ROOT, '.fvm/flutter_sdk')
    if (File.exist?(link) || File.symlink?(link)) && !File.identical?(link, sdk)
      raise '项目 SDK 链接与 FVM stable 不一致，请先核对本地配置'
    end
    prepare('fvm', 'install', 'stable', '--skip-pub-get') unless File.exist?(sdk)
    raise 'stable 来源不是官方 Flutter' unless OFFICIAL.match?(git(sdk, 'remote', 'get-url', 'origin'))

    if git(sdk, 'rev-parse', 'HEAD') != release['hash']
      raise 'stable SDK 有本地改动，已保留，停止升级' unless git(sdk, 'status', '--porcelain').empty?
      raise 'SDK 未跟踪 stable 分支' unless git(sdk, 'symbolic-ref', '--short', 'HEAD') == 'stable'

      prepare(File.join(sdk, FLUTTER_BIN), 'upgrade')
    end
    raise 'stable 提交与发布清单不符' unless git(sdk, 'rev-parse', 'HEAD') == release['hash']

    run!('fvm', 'use', 'stable', '--skip-pub-get') unless File.exist?(link)
    raise 'FVM 未绑定到官方 stable' unless File.identical?(link, sdk)

    sdk
  end

  def verify_source(sdk, tag, sha)
    links = %w[.git bin bin/flutter bin/flutter.bat].any? { |part| File.symlink?(File.join(sdk, part)) }
    raise '鸿蒙 SDK 目录异常' if links || File.symlink?(sdk) || !File.directory?(File.join(sdk, '.git'))
    valid = git(sdk, 'remote', 'get-url', 'origin') == CPF &&
            git(sdk, 'rev-parse', 'HEAD') == sha &&
            git(sdk, 'rev-parse', "refs/tags/#{tag}^{commit}") == sha &&
            git(sdk, 'status', '--porcelain', '--untracked-files=no').empty?
    raise '鸿蒙 SDK 来源、标签或源码状态异常，已保留原缓存' unless valid
  end

  def ohos_sdk(tag, sha)
    cache = ENV.fetch('JOBS_HARMONY_FVM_CACHE') do
      parent = Gem.win_platform? ? ENV.fetch('LOCALAPPDATA') : File.join(Dir.home, 'Library/Caches')
      File.join(parent, 'JobsFlutter/fvm/harmony')
    end
    raise 'JOBS_HARMONY_FVM_CACHE 须为绝对路径' unless File.absolute_path(cache) == cache.tr('\\', '/')
    cache = File.absolute_path(cache)

    ENV.update('FVM_CACHE_PATH' => cache, 'FVM_FLUTTER_URL' => CPF, 'FVM_USE_GIT_CACHE' => 'false')
    versions = File.join(cache, 'versions')
    raise 'FVM 未采用独立鸿蒙缓存' unless fvm_versions == versions

    name = "custom_jobs_ohos_#{sha}"
    sdk = File.join(versions, name)
    lock = File.join(cache, '.locks', name)
    [cache, versions, File.dirname(lock), sdk].each do |path|
      raise "鸿蒙缓存路径不能是符号链接 #{path}" if File.symlink?(path)
    end
    FileUtils.mkdir_p([versions, File.dirname(lock)])
    begin
      Dir.mkdir(lock)
    rescue Errno::EEXIST
      raise "鸿蒙 SDK 正被其他进程准备，请稍后重试 #{lock}"
    end
    begin
      unless File.exist?(sdk)
        # 在同卷临时目录验明 tag 和提交后再发布，失败不触碰已有版本。
        Dir.mktmpdir('.jobs-ohos-', versions) do |stage|
          checkout = File.join(stage, 'sdk')
          acquire('git', 'clone', '--progress', '--depth=1', '--single-branch', '--branch', tag, CPF, checkout)
          verify_source(checkout, tag, sha)
          record = JSON.pretty_generate(tag: tag, commit: sha, repo: CPF)
          File.open(File.join(checkout, '.jobs-harmony-source.json'), 'wx') { |file| file.write(record) }
          File.rename(checkout, sdk)
        end
      end
      verify_source(sdk, tag, sha)
      # 适配版从自身的 OHOS engine 获取 Dart，不能套用主线 engine 的制品地址。
      unless File.file?(File.join(sdk, 'bin/cache/dart-sdk/version'))
        flutter = File.join(sdk, FLUTTER_BIN)
        acquire(flutter, '--version', '--no-version-check')
      end
    ensure
      Dir.rmdir(lock)
    end
    sdk
  end

  def metadata(sdk, version, sha, ohos)
    flutter = File.join(sdk, FLUTTER_BIN)
    raise "SDK 缺少可执行文件 #{flutter}" unless File.executable?(flutter) && !File.symlink?(flutter)

    dart = File.join(sdk, 'bin/cache/dart-sdk/version')
    prepare(flutter, '--version', '--no-version-check') unless ohos || File.file?(dart)
    info = JSON.parse(capture(flutter, '--version', '--machine'))
    valid = info['frameworkRevision'] == sha && info['frameworkVersion'] == version &&
            info['dartSdkVersion'] == File.read(dart).strip
    raise 'Flutter / Dart 实际版本或提交与目标不一致' unless valid
    if ohos
      raise '鸿蒙 SDK 缺少 build hap' unless capture(flutter, 'build', '-h').match?(/^\s*hap\b/)
    elsif info['channel'] != 'stable'
      raise '官方 SDK 不在 stable 频道'
    end
    warn "实际 Flutter #{version} · Dart #{info['dartSdkVersion']} · #{sdk}"
    [flutter, info]
  end

  def satisfies?(version, constraint)
    return true if !constraint || constraint == 'any'

    parts = constraint.split
    if constraint.start_with?('^')
      lower = Gem::Version.new(constraint.delete_prefix('^'))
      upper = lower.segments
      index = upper.index(&:positive?) || upper.size - 1
      upper = upper.take(index + 1)
      upper[index] += 1
      parts = [">=#{lower}", "<#{upper.join('.')}"]
    end
    Gem::Requirement.new(*parts).satisfied_by?(Gem::Version.new(version))
  end

  def check_project(dir, base, dart, seen = {})
    file = File.realpath(File.join(dir, 'pubspec.yaml'))
    return if seen[file]

    seen[file] = true
    spec = YAML.safe_load(File.read(file))
    env = spec.fetch('environment', {})
    unless satisfies?(base, env['flutter']) && satisfies?(dart, env['sdk'])
      raise "#{file} 要求 Flutter #{env['flutter']}、Dart #{env['sdk']}。当前 Flutter #{base}、Dart #{dart}，未降低约束"
    end
    deps = spec.fetch('dependencies', {})
    if seen.size == 1
      deps = deps.merge(spec.fetch('dev_dependencies', {})).merge(spec.fetch('dependency_overrides', {}))
    end
    deps.each_value do |dep|
      next unless dep.is_a?(Hash) && dep['path']

      check_project(File.expand_path(dep['path'], dir), base, dart, seen)
    end
  end

  # HDC 按完整设备 ID 匹配。显式指定平台时无需枚举设备。
  def automatic_target(args)
    return %w[hap app].include?(args[1]) ? 'ohos' : 'stable' if args.first == 'build'

    option = args.index { |arg| %w[-d --device-id].include?(arg) }
    id = option ? args[option + 1] : args.grep(/\A(?:-d|--device-id)=/).first&.split('=', 2)&.last
    raise '自动选择 SDK 需要 run -d <完整设备 ID>，也可明确指定 stable 或 ohos' if id.to_s.empty?

    hdc_targets.include?(id) ? 'ohos' : 'stable'
  end

  def hdc_targets
    executable = Gem.win_platform? ? 'hdc.exe' : 'hdc'
    paths = ENV.fetch('PATH', '').split(File::PATH_SEPARATOR)
    paths << File.join(ENV['DEVECO_SDK_HOME'], 'default/openharmony/toolchains') if ENV['DEVECO_SDK_HOME']
    paths << '/Applications/DevEco-Studio.app/Contents/sdk/default/openharmony/toolchains' if RUBY_PLATFORM.include?('darwin')
    hdc = paths.map { |dir| File.join(dir, executable) }.find { |path| File.executable?(path) }
    return [] unless hdc

    capture(hdc, 'list', 'targets').lines.map(&:strip).reject { |id| id.empty? || id == '[Empty]' }.uniq
  end

  def packages
    Dir.chdir(ROOT) do
      Dir.glob('JobsByPubs/{*,*/example}/pubspec.yaml').map { |file| File.dirname(file) }.sort
    end
  end

  # 普通清单是依赖和资源的唯一来源。专版只能改 SDK 约束和单个依赖。
  def harmony_spec(source, legacy:)
    spec = YAML.safe_load(File.read(File.join(source, 'pubspec.yaml')))
    path = File.join(source, 'pubspec.ohos.yaml')
    diff = YAML.safe_load(File.read(path))
    raise "缺少专版 SDK 约束 #{path}" unless %w[sdk flutter].all? { |key| diff.dig('environment', key).is_a?(String) }

    diff.each do |key, changes|
      if key == 'flutter'
        plugin = changes.dig('plugin', 'platforms', 'ohos')
        platforms = spec.dig('flutter', 'plugin', 'platforms')
        raise "缺少鸿蒙插件实现 #{path}" unless platforms && plugin && plugin['pluginClass'] &&
                                             File.file?(File.join(source, 'ohos/index.ets'))

        platforms['ohos'] = plugin
        next
      end
      unless %w[environment dependencies dev_dependencies].include?(key) && changes.is_a?(Hash)
        raise "不支持的专版字段 #{path} · #{key}"
      end
      spec[key] = spec.fetch(key, {}).merge(changes) if legacy || key == 'environment'
    end
    spec
  end

  # 各端插件来自同一个发布提交。只拉取该标签，避免 Pub 完整克隆多包仓库。
  def plugin_source(config, workspace)
    cache = File.join(ENV.fetch('FVM_CACHE_PATH'), 'plugins')
    commit = config.fetch('commit')
    tag = config.fetch('tag')
    repo = "https://gitcode.com/#{config.fetch('repo')}.git"
    raise '无效的鸿蒙插件提交' unless SHA.match?(commit)

    path = File.join(cache, commit)
    raise "鸿蒙插件缓存不能是链接 #{path}" if File.symlink?(cache) || File.symlink?(path)
    FileUtils.mkdir_p(cache)
    verify = lambda do |dir|
      valid = git(dir, 'remote', 'get-url', 'origin') == repo &&
              git(dir, 'rev-parse', 'HEAD') == commit &&
              git(dir, 'rev-parse', "refs/tags/#{tag}^{commit}") == commit
      raise "鸿蒙插件来源、提交或源码异常，保留缓存 #{dir}" unless valid
    end
    File.open("#{path}.lock", 'a') do |lock|
      lock.flock(File::LOCK_EX)
      if File.directory?(path)
        verify.call(path)
      else
        Dir.mktmpdir('.plugin-', cache) do |dir|
          checkout = File.join(dir, 'source')
          acquire('git', 'clone', '--progress', '--no-checkout', '--depth=1', '--single-branch', '--branch', tag, repo, checkout)
          verify.call(checkout)
          File.rename(checkout, path)
        end
      end
    end
    # Hvigor 会重写插件的 BuildProfile.ets，构建只能使用按提交导出的工作副本。
    folder = File.join(cache, 'build', File.basename(workspace))
    dest = File.join(folder, commit)
    raise "插件工作目录异常 #{dest}" if File.symlink?(dest)
    return dest if File.directory?(dest)

    FileUtils.mkdir_p(folder)
    Dir.mktmpdir('.source-', folder) do |tmp|
      archive = File.join(tmp, 'plugin.tar')
      source = File.join(tmp, 'source')
      Dir.mkdir(source)
      paths = [config.fetch('directory', '.'), *config.fetch('include', [])]
      run!('git', '-C', path, 'archive', '--format=tar', "--output=#{archive}", commit, '--', *paths)
      run!('tar', '-xf', archive, '-C', source)
      File.rename(source, dest)
    end
    dest
  end

  # Pub 只采纳当前根包的 overrides，因此独立测试也要计算间接引用的自建包。
  def add_plugin_overrides(specs, workspace)
    file = File.join(ROOT, HARMONY_HOST, 'ohos_plugins.yaml')
    return unless File.file?(file)

    configs = YAML.safe_load(File.read(file))
    local = specs.values.map { |spec| [spec.fetch('name'), spec] }.to_h
    resolved = {}
    specs.each_value do |spec|
      pending = spec.fetch('dependencies', {}).keys + spec.fetch('dev_dependencies', {}).keys
      seen = {}
      until pending.empty?
        name = pending.pop
        next if seen[name]

        seen[name] = true
        pending.concat(local[name].fetch('dependencies', {}).keys) if local[name]
        config = configs[name]
        next unless config

        pending.concat(config.fetch('requires', []))
        source = resolved[name] ||= plugin_source(config, workspace)
        overrides = spec['dependency_overrides'] ||= {}
        config.fetch('packages').each do |pkg|
          path = config['directory'] ? File.join(source, config['directory'], pkg) : source
          raise "缺少鸿蒙依赖 #{pkg}" unless File.file?(File.join(path, 'pubspec.yaml'))
          overrides[pkg] = { 'path' => path }
        end
      end
    end
  end

  def write_changed(path, data)
    raise "缓存文件不能为符号链接 #{path}" if File.symlink?(path)
    return if File.file?(path) && File.binread(path) == data.b

    Dir.mktmpdir('.write-', File.dirname(path)) do |tmp|
      file = File.join(tmp, 'content')
      File.binwrite(file, data)
      File.rename(file, path)
    end
  end

  def link_sdk(dir, sdk)
    fvm = File.join(dir, '.fvm')
    FileUtils.mkdir_p(fvm)
    link = File.join(fvm, 'flutter_sdk')
    unless File.exist?(link) || File.symlink?(link)
      if Gem.win_platform?
        # Windows 目录联接无需管理员权限，目录参数不拼入 PowerShell 代码。
        run!({ 'JOBS_LINK' => link, 'JOBS_SDK' => sdk }, 'powershell.exe', '-NoProfile', '-NonInteractive',
             '-Command', 'New-Item -ItemType Junction -Path $env:JOBS_LINK -Target $env:JOBS_SDK -ErrorAction Stop')
      else
        File.symlink(sdk, link)
      end
    end
    raise "鸿蒙工程的 SDK 链接异常 #{link}" unless File.identical?(link, sdk)

    config = { flutter: File.basename(sdk), cachePath: ENV.fetch('FVM_CACHE_PATH'),
               updateVscodeSettings: false, updateMelosSettings: false }
    write_changed(File.join(dir, '.fvmrc'), JSON.pretty_generate(config))
  end

  # Dart 分析器会把链接目录解析回普通版。只复制受管源码，保留各自的锁和编译产物。
  def map_sources(source, dest, legacy: false)
    parts = %w[lib assets test integration_test tool bin analysis_options.yaml]
    parts << 'ohos' if File.file?(File.join(source, 'ohos/index.ets'))
    parts << '上拉加载&下拉刷新' if source.end_with?('/JobsRefreshByPub/example')
    parts << 'example/lib' if File.directory?(File.join(source, 'example/lib')) && !File.file?(File.join(source, 'example/pubspec.yaml'))
    parts.select! { |name| File.exist?(File.join(source, name)) }
    Dir.mktmpdir('.source-', dest) do |stage|
      parts.each do |name|
        from = File.join(source, name)
        raise "源码目录不能为链接 #{from}" if File.symlink?(from)
        FileUtils.mkdir_p(File.dirname(File.join(stage, name)))
        FileUtils.cp_r(from, File.join(stage, name), preserve: true)
      end
      patch = File.join(source, 'flutter.ohos.patch')
      # 音频插件的 API 与 Flutter 基线无关，跟随专版插件配置。
      if File.file?(patch) && (legacy || File.basename(source) == 'JobsDemoFoundationByPub')
        # 仅在缓存内应用，遇到上游源码变化导致补丁不匹配时立即停止。
        run!('git', 'apply', '--whitespace=nowarn', '--include=lib/*', patch, dir: stage)
      end
      parts.each do |name|
        target = File.join(dest, name)
        raise "副本路径异常 #{target}" if File.symlink?(target)
        FileUtils.mkdir_p(File.dirname(target))
        previous = File.join(stage, ".old-#{name.tr('/', '_')}")
        File.rename(target, previous) if File.exist?(target)
        begin
          File.rename(File.join(stage, name), target)
        rescue SystemCallError
          File.rename(previous, target) if File.exist?(previous)
          raise
        end
      end
    end
  end

  def prepare_host(dir, flutter, name)
    platform = File.join(dir, 'ohos')
    raise '鸿蒙平台目录不能为符号链接' if File.symlink?(platform)
    unless File.directory?(platform)
      Dir.mktmpdir('host-', dir) do |tmp|
        run!(flutter, 'create', '--platforms=ohos', "--project-name=#{name}", '--org=com.jobs.demo',
             '--empty', '--no-pub', tmp, dir: dir)
        File.rename(File.join(tmp, 'ohos'), platform)
      end
    end
    return unless name == 'jobs_flutter_base_config'

    prepare_permissions(platform)
    # EngageLab 和友盟随包提供字节码 HAR，默认模板需开启规范化 OHM URL。
    profile = File.join(platform, 'build-profile.json5')
    if File.file?(profile)
      content = File.read(profile)
      unless content.include?('useNormalizedOHMUrl')
        product = /("products"\s*:\s*\[\s*\{)([^\[\]]*?"name"\s*:\s*"default")/
        raise '请核对鸿蒙默认产品的 buildOption.strictMode.useNormalizedOHMUrl' if !content.match?(product) || content.include?('"buildOption"')

        option = { strictMode: { useNormalizedOHMUrl: true } }
        write_changed(profile, content.sub(product) { "#{$1}\n        \"buildOption\": #{JSON.generate(option)},#{$2}" })
      end
    end

    entry = File.join(platform, 'entry/src/main/ets/entryability')
    raise '缺少鸿蒙 EntryAbility' unless File.file?(File.join(entry, 'EntryAbility.ets'))

    %w[EntryAbility.ets JobsNativeDemoPlugin.ets JobsNativeDatabase.ets].each do |file|
      write_changed(File.join(entry, file), File.binread(File.join(ROOT, HARMONY_HOST, 'entryability', file)))
    end
  end

  # 只声明随包通道使用的权限。运行时授权由用户触发对应功能时申请。
  def prepare_permissions(platform)
    main = File.join(platform, 'entry/src/main')
    module_path = File.join(main, 'module.json5')
    return unless File.file?(module_path)

    strings_path = File.join(main, 'resources/base/element/string.json')
    texts = JSON.parse(File.read(strings_path))
    reasons = {
      'MICROPHONE' => '用于录音实验室录制你主动开始的音频。',
      'ACCESS_BLUETOOTH' => '用于蓝牙实验室发现和连接你选择的外设。',
      'READ_PASTEBOARD' => '用于读取你在系统能力实验室选择粘贴的内容。',
      'CAMERA' => '用于拍摄你选择识别或添加的照片。'
    }
    manifest = File.read(module_path)
    permissions = []
    (%w[ACCELEROMETER GYROSCOPE PRIVACY_WINDOW] + reasons.keys).each do |name|
      permission = "ohos.permission.#{name}"
      next if manifest.include?(%Q{"#{permission}"})

      item = { name: permission }
      if reasons.key?(name)
        key = "jobs_permission_#{name.downcase}"
        item[:reason] = "$string:#{key}"
        item[:usedScene] = { abilities: ['EntryAbility'], when: 'inuse' }
        texts.fetch('string') << { 'name' => key, 'value' => reasons[name] } unless texts['string'].any? { |row| row['name'] == key }
      end
      permissions << JSON.generate(item)
    end
    return if permissions.empty?

    marker = /"requestPermissions"\s*:\s*\[/
    raise '找不到宿主的 requestPermissions' unless manifest.match?(marker)

    write_changed(strings_path, JSON.pretty_generate(texts))
    write_changed(module_path, manifest.sub(marker) { |start| "#{start}\n      #{permissions.join(",\n      ")}," })
  end

  def harmony_workspace(sdk, flutter, package, command, legacy)
    # 同名仓库、不同工作树和不同适配提交互不复用构建产物。
    key = Digest::SHA256.hexdigest(['copy', File.realpath(ROOT), File.basename(sdk)].join("\0"))[0, 24]
    root = File.join(ENV.fetch('FVM_CACHE_PATH'), 'projects', key)
    raise '鸿蒙工程缓存不能为符号链接' if File.symlink?(root)
    FileUtils.mkdir_p(root)
    dir = package ? File.join(root, package) : root
    File.open(File.join(root, '.prepare.lock'), 'a') do |lock|
      lock.flock(File::LOCK_EX)
      specs = (['.'] + packages).map do |relative|
        [relative, harmony_spec(File.join(ROOT, relative), legacy: legacy)]
      end.to_h
      add_plugin_overrides(specs, root)
      specs.each do |relative, spec|
        source = File.join(ROOT, relative)
        dest = File.join(root, relative)
        FileUtils.mkdir_p(dest)
        # 右键工具按单文档读取，首行直接保留包名。
        manifest = YAML.dump(spec).sub(/\A---\r?\n/, '')
        write_changed(File.join(dest, 'pubspec.yaml'), manifest)
        map_sources(source, dest, legacy: legacy)
      end
      %w[material_ui cupertino_ui].each do |name|
        next unless legacy

        relative = File.join(HARMONY_HOST, 'compat', name)
        source = File.join(ROOT, relative)
        dest = File.join(root, relative)
        FileUtils.mkdir_p(File.join(dest, 'lib'))
        write_changed(File.join(dest, 'pubspec.yaml'), File.binread(File.join(source, 'pubspec.yaml')))
        write_changed(File.join(dest, 'lib', "#{name}.dart"), File.binread(File.join(source, "#{name}.dart.tmpl")))
      end
      link_sdk(root, sdk)
      link_sdk(dir, sdk) if package
      if %w[launcher run build].include?(command)
        spec = YAML.safe_load(File.read(File.join(dir, 'pubspec.yaml')))
        prepare_host(dir, flutter, spec.fetch('name'))
      end
    end
    warn "鸿蒙专版工程 · #{dir}"
    dir
  end

  # Hvigor 会把 Flutter 目标拼进 shell 命令。用安全的相对文件名转导出原 main。
  def harmony_target(args, source, dir)
    index = args.index { |arg| %w[-t --target].include?(arg) || arg.match?(/\A(?:-t|--target)=/) }
    return unless index

    prefix = args[index][/\A(?:-t|--target)=/].to_s
    index += 1 if prefix.empty?
    path = args.fetch(index).delete_prefix(prefix).tr('\\', '/')
    path = path.delete_prefix("#{source}/").delete_prefix("#{dir}/")
    target = File.expand_path(path, dir)
    unless target.start_with?("#{dir}/") && target.end_with?('.dart') && File.file?(target)
      raise "专版目录内找不到 Dart 入口 #{path}"
    end
    path = target.delete_prefix("#{dir}/")
    unless path.match?(%r{\A[\p{L}\p{N}_./@-]+\z})
      uri = URI::DEFAULT_PARSER.escape(path, %r{[^a-zA-Z0-9_./-]})
      path = "jobs_target_#{Digest::SHA256.hexdigest(uri)[0, 16]}.dart"
      write_changed(File.join(dir, path), "export '#{uri}' show main;\n")
    end
    args[index] = prefix + path
  end

  def configure_deveco
    studio = '/Applications/DevEco-Studio.app/Contents'
    return unless RUBY_PLATFORM.include?('darwin') && File.directory?(studio)

    ENV['DEVECO_SDK_HOME'] ||= File.join(studio, 'sdk')
    ENV['DEVECO_NODE_HOME'] ||= File.join(studio, 'tools/node')
    ENV['DEVECO_HVIGOR_HOME'] ||= File.join(studio, 'tools/hvigor')
    tools = [File.join(studio, 'tools/ohpm/bin'), File.join(ENV['DEVECO_NODE_HOME'], 'bin'),
             File.join(ENV['DEVECO_HVIGOR_HOME'], 'bin'), File.join(ENV['DEVECO_SDK_HOME'], 'default/openharmony/toolchains')]
    ENV['PATH'] = ([ENV['PATH']] + tools).join(File::PATH_SEPARATOR)
  end

  def main(args)
    target = %w[run build].include?(args.first) ? automatic_target(args) : args.shift
    return puts(USAGE) if %w[-h --help].include?(target)
    raise USAGE unless (target == 'versions' && args.empty?) || (TARGETS.include?(target) && !args.empty?)

    ohos = target == 'ohos'
    host = ohos && args.first == '--host'
    dir = ROOT
    package_index = args.first == 'run' ? 1 : 0
    if args[package_index] == '--package'
      raise USAGE unless args.size >= 3

      package = File.join('JobsByPubs', args.slice!(package_index, 2).last)
      raise '只支持 JobsByPubs 下的本地包或其 example' unless packages.include?(package)

      dir = File.join(ROOT, package)
    elsif host
      raise USAGE unless args.size >= 3

      args.shift
      dir = File.realpath(args.shift)
      spec = YAML.safe_load(File.read(File.join(dir, 'pubspec.yaml')))
      raise '只允许独立鸿蒙验收宿主' unless spec['name'] == 'jobs_harmony_native_demo' && !File.identical?(dir, ROOT)
    end
    raise USAGE if args.first&.start_with?('-') && args.first != '--version'
    raise '此入口禁止改动 SDK 频道或版本' if %w[channel downgrade upgrade].include?(args.first)
    if args.first == 'build' && (args[1].to_s.empty? || args[1].start_with?('-') || ohos != %w[hap app].include?(args[1]))
      raise '请选择正确平台，鸿蒙使用 build hap 或 build app'
    end
    raise USAGE if %w[check sdk-path launcher].include?(args.first) && args.length != 1
    Dir.chdir(ROOT)
    raise '请保留项目 .fvmrc 的 stable 默认频道' unless JSON.parse(File.read('.fvmrc'))['flutter'] == 'stable'

    %w[GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE].each { |key| ENV.delete(key) }
    ENV['GIT_TERMINAL_PROMPT'] = '0'
    stable = stable_release
    tag, sha = ohos_release(stable['version']) if ohos || target == 'versions'
    if target == 'versions'
      puts "stable #{stable['version']} · Dart #{stable['dart_sdk_version']}\nohos #{tag} · #{sha}"
      return
    end
    sdk = ohos ? ohos_sdk(tag, sha) : stable_sdk(stable)
    flutter, info = metadata(sdk, tag || stable['version'], sha || stable['hash'], ohos)
    dart = info.fetch('dartSdkVersion')
    raise 'Dart 与官方发布清单不一致' unless ohos || dart == stable['dart_sdk_version']
    return puts(flutter) if args == ['sdk-path']
    return puts(JSON.generate(info)) if args == %w[--version --machine]
    args << '--no-version-check' if args == ['--version']
    configure_deveco if ohos
    exec(flutter, *args, chdir: dir) if args == %w[devices --machine]

    unless %w[--version doctor devices].include?(args.first)
      specialized = ohos && !host && File.file?(File.join(ROOT, 'pubspec.ohos.yaml'))
      if specialized
        baseline = YAML.safe_load(File.read(File.join(ROOT, 'pubspec.yaml'))).fetch('environment')
        legacy = !satisfies?(TAG.match(tag)[1], baseline.fetch('flutter')) || !satisfies?(dart, baseline.fetch('sdk'))
        source = dir
        dir = harmony_workspace(sdk, flutter, package, args.first, legacy)
        harmony_target(args, source, dir) if %w[run build].include?(args.first)
      end
      check_project(dir, ohos ? TAG.match(tag)[1] : stable['version'], dart)
      if ohos && !specialized && !File.directory?(File.join(dir, 'ohos'))
        raise '当前工程缺少 ohos/，请先准备鸿蒙宿主'
      end
      return warn('SDK 与工程版本约束匹配') if args == ['check']
      return puts(JSON.generate(root: dir, flutter: flutter)) if args == ['launcher']
    end
    command = ohos ? ['spawn', File.basename(sdk)] : ['flutter']
    exec('fvm', *command, *args, chdir: dir)
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    JobsFlutter.main(ARGV)
  rescue Interrupt
    exit 130
  rescue StandardError => e
    warn "Flutter SDK 选择失败 · #{e.message}"
    exit 1
  end
end

# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'minitest/autorun'
require 'open3'
require 'rbconfig'
require 'tmpdir'
require 'yaml'
require_relative '../flutter'

class FlutterProjectSdkTest < Minitest::Test
  STABLE = 'a' * 40
  OHOS = 'b' * 40
  TAG = '3.44.10+ohos-1.0.10'
  DEVICE = ['run', '-d', '设备 1', '-t', 'lib/我的 Demo.dart', '--dart-define=key=a&b'].freeze

  # 子进程只看临时 PATH，不认识的调用直接报错，禁止安装真实工具链。
  TOOL = <<~'RUBY'
    #!/usr/bin/env ruby
    require 'json'
    tool = File.basename($0)
    home = ENV.fetch('HOME')
    File.open("#{home}/calls", 'a') { |log| log.puts JSON.generate([tool, *ARGV]) }
    case tool
    when 'hdc'
      abort 'unexpected device command' unless ARGV == %w[list targets]
      puts ENV.fetch('HDC_TARGETS', '[Empty]')
    when 'curl'
      exit 28 if ENV['FIXTURE_OFFICIAL_OFFLINE'] && ARGV.last.include?('googleapis.com')
      abort 'unexpected URL' unless ARGV.any? { |arg| arg.match?(%r{/releases_\w+\.json\z}) }
      puts File.read("#{home}/releases.json")
    when 'git'
      if ARGV.include?('ls-remote')
        puts File.read("#{home}/refs")
      elsif ARGV.first == 'clone'
        require 'fileutils'
        abort 'unexpected repository' unless ARGV[-2] == 'https://gitcode.com/CPF-Flutter/flutter_flutter.git'
        FileUtils.cp_r("#{home}/origin", ARGV.last)
      else
        sdk = ARGV.include?('-C') ? ARGV[ARGV.index('-C') + 1] : Dir.pwd
        info = JSON.parse(File.read("#{sdk}/bin/cache/flutter.version.json"))
        case
        when ARGV.include?('rev-parse') then puts info.fetch('frameworkRevision')
        when ARGV.include?('remote'), ARGV.include?('config') then puts info.fetch('repositoryUrl')
        when ARGV.include?('status') then puts ENV.fetch('SDK_CHANGES', '')
        when ARGV.include?('symbolic-ref'), ARGV.include?('branch') then puts info.fetch('channel')
        else abort "unexpected git arguments: #{ARGV.inspect}"
        end
      end
    when 'fvm'
      cache = ENV.fetch('FVM_CACHE_PATH')
      case ARGV.shift
      when 'api' then puts JSON.generate(context: { versionsCachePath: "#{cache}/versions" })
      when 'install'
        abort 'unexpected install' unless ARGV == %w[stable --skip-pub-get] && !File.exist?('pubspec.yaml')
        File.rename("#{home}/new-stable", "#{cache}/versions/stable")
      when 'use'
        abort 'unexpected use' unless ARGV == %w[stable --skip-pub-get] && Dir.pwd == ENV.fetch('RUN_CWD')
        File.symlink("#{cache}/versions/stable", './.fvm/flutter_sdk')
      when 'flutter'
        dir = Dir.pwd
        dir = File.dirname(dir) until File.file?("#{dir}/.fvmrc") || File.dirname(dir) == dir
        exec("#{dir}/.fvm/flutter_sdk/bin/flutter", *ARGV)
      when 'spawn' then exec("#{cache}/versions/#{ARGV.shift}/bin/flutter", *ARGV)
      else abort 'unexpected fvm mutation'
      end
    when 'flutter'
      case ARGV.first
      when 'upgrade'
        abort 'upgrade in app' if File.exist?('pubspec.yaml')
        require 'fileutils'
        FileUtils.cp_r("#{home}/new-stable/bin/cache/.", "#{File.dirname($0)}/cache")
      when '--version' then puts File.read("#{File.dirname($0)}/cache/flutter.version.json")
      when 'devices' then puts JSON.generate([{ id: 'chrome' }])
      when 'create'
        require 'fileutils'
        abort 'unexpected host' unless ARGV.include?('--platforms=ohos') && ARGV.include?('--no-pub')
        folder = "#{ARGV.last}/ohos/entry/src/main/ets/entryability"
        FileUtils.mkdir_p(folder)
        File.write("#{ARGV.last}/ohos/build-profile.json5", JSON.generate(app: { products: [{ name: 'default' }] }))
        File.write("#{folder}/EntryAbility.ets", 'generated')
        puts 'create 输出不能混进 launcher JSON'
      when 'build' then puts ENV.fetch('BUILD_HELP', '  hap   Build an OpenHarmony HAP.')
      when 'run'
        abort 'wrong working directory' unless Dir.pwd == ENV.fetch('RUN_CWD')
        exit Integer(ENV.fetch('RUN_EXIT', '0'))
      else abort "unexpected flutter arguments: #{ARGV.inspect}"
      end
    end
  RUBY

  def setup
    @home = File.realpath(Dir.mktmpdir('jobs-flutter-'))
    @project = "#{@home}/测试 项目"
    @entry = "#{@project}/Scripts/Tools/flutter.rb/flutter.rb"
    @stable = "#{@home}/fvm/versions/stable"
    @ohos = "#{@home}/鸿蒙 缓存/versions/custom_jobs_ohos_#{OHOS}"
    @env = {
      'HOME' => @home, 'TMPDIR' => @home, 'PATH' => "#{@home}/bin", 'LANG' => 'en_US.UTF-8',
      'FVM_CACHE_PATH' => "#{@home}/fvm", 'JOBS_HARMONY_FVM_CACHE' => "#{@home}/鸿蒙 缓存",
      'RUN_CWD' => @project
    }
    FileUtils.mkdir_p([File.dirname(@entry), "#{@project}/.fvm", "#{@home}/bin"])
    FileUtils.cp(File.expand_path('../flutter.rb', __dir__), @entry)
    adapter = "#{@project}/Scripts/ScriptsByDevTools/Scripts/【MacOS】FlutterSDK命令适配.sh/【MacOS】FlutterSDK命令适配.sh"
    FileUtils.mkdir_p(File.dirname(adapter))
    File.write(adapter, "exec \"$@\"\n")
    File.symlink(RbConfig.ruby, "#{@home}/bin/ruby")
    # MacOS 系统 Ruby 初始化 RbConfig 时需要识别 CPU。
    File.symlink('/usr/bin/uname', "#{@home}/bin/uname") if File.executable?('/usr/bin/uname')
    %w[curl git fvm hdc].each { |name| executable("#{@home}/bin/#{name}") }
    sdk(@stable, '3.50.3', '3.14.3', STABLE, 'https://github.com/flutter/flutter.git')
    sdk(@ohos, TAG, '3.12.2', OHOS, 'https://gitcode.com/CPF-Flutter/flutter_flutter.git')
    File.symlink(@stable, "#{@project}/.fvm/flutter_sdk")
    File.write("#{@project}/.fvmrc", File.read(File.expand_path('../../../../.fvmrc', __dir__)))
    File.write("#{@project}/pubspec.lock", "# keep me\n")
    constraints('3.50.0', '3.14.0')
    manifest = {
      current_release: { stable: STABLE },
      releases: [
        { channel: 'stable', version: '3.47.7', hash: 'c' * 40, dart_sdk_version: '3.13.0' },
        { channel: 'stable', version: '3.50.3', hash: STABLE, dart_sdk_version: '3.14.3' }
      ].flat_map { |row| %w[x64 arm64].map { |arch| row.merge(dart_sdk_arch: arch) } }
    }
    File.write("#{@home}/releases.json", JSON.generate(manifest))
    refs(TAG, '3.44.10+ohos-1.0.9', '3.44.9-ohos-1.0.20', '3.50.0+ohos-0.0.1-pre',
         '3.49.8-ohos-1.0.1-beta', '3.50.3+ohos-1.0.0-canary1', '3.50.4+ohos-1.0.0')
  end

  def teardown
    FileUtils.remove_entry(@home)
  end

  def executable(path)
    File.write(path, TOOL)
    File.chmod(0o700, path)
  end

  def sdk(root, version, dart, commit, repo)
    FileUtils.mkdir_p(["#{root}/.git", "#{root}/bin/cache/dart-sdk/bin"])
    info = { channel: commit == STABLE ? 'stable' : 'unknown', frameworkVersion: version,
             dartSdkVersion: dart, frameworkRevision: commit, repositoryUrl: repo }
    File.write("#{root}/bin/cache/flutter.version.json", JSON.generate(info))
    File.write("#{root}/bin/cache/dart-sdk/version", dart)
    executable("#{root}/bin/flutter")
    executable("#{root}/bin/cache/dart-sdk/bin/dart")
  end

  def refs(*tags)
    File.write("#{@home}/refs", tags.map.with_index { |tag, index|
      "#{index.zero? ? OHOS : 'd' * 40}\trefs/tags/#{tag}\n"
    }.join)
  end

  def constraints(flutter, dart)
    File.write("#{@project}/pubspec.yaml", <<~YAML)
      name: jobs_flutter_base_config
      environment:
        sdk: ">=#{dart} <4.0.0"
        flutter: ">=#{flutter}"
      dependencies:
        flutter:
          sdk: flutter
    YAML
  end

  def invoke(*args, code: 0)
    tracked = %w[.fvmrc pubspec.yaml pubspec.lock].map { |name| "#{@project}/#{name}" }
    original = tracked.map { |path| File.binread(path) }
    File.write("#{@home}/calls", '')
    @stdout, errors, status = Open3.capture3(@env, RbConfig.ruby, @entry, *args, chdir: @home, unsetenv_others: true)
    output = @stdout + errors
    @calls = File.readlines("#{@home}/calls").map { |line| JSON.parse(line) }
    assert_equal original, tracked.map { |path| File.binread(path) }
    assert_equal @stable, File.readlink("#{@project}/.fvm/flutter_sdk")
    if code
      assert_equal code, status.exitstatus, output
    else
      assert_includes [1, 2], status.exitstatus, output
      refute @calls.any? { |call| call.include?('run') }, @calls.inspect
    end
    output
  end

  def test_manifest_failure_does_not_query_mainland_mirrors_outside_mainland
    %w[US unknown].each do |region|
      @env['JOBS_DOWNLOAD_REGION'] = region
      @env['FIXTURE_OFFICIAL_OFFLINE'] = '1'
      invoke('versions', code: nil)
      urls = @calls.select { |cmd| cmd.first == 'curl' }.map(&:last)
      assert_equal %w[storage.googleapis.com www.googleapis.com], urls.map { |url| URI(url).host }
    end
    @env['JOBS_DOWNLOAD_REGION'] = 'CN'
    invoke('versions')
    assert_equal 'storage.flutter-io.cn', URI(@calls.find { |cmd| cmd.first == 'curl' }.last).host
  end

  def test_versions_choose_current_stable_and_latest_release_within_ceiling
    output = invoke('versions')
    assert_includes output, '3.50.3'
    assert_includes output, TAG
    refute @calls.any? { |call| %w[fvm flutter].include?(call.first) }
    # 带注释的 Git 标签使用解引用后的提交，而非标签对象本身。
    refs('3.41.10-ohos-1.0.2^{}', '3.41.10-ohos-1.0.2', '3.41.9+ohos-1.0.10')
    output = invoke('versions')
    assert_includes output, '3.41.10-ohos-1.0.2'
    assert_includes output, OHOS
  end

  def split_project
    tools = File.expand_path('../../HarmonyHost', __dir__)
    %w[compat entryability].each do |part|
      target = "#{@project}/Scripts/Tools/HarmonyHost"
      FileUtils.mkdir_p(target)
      FileUtils.cp_r("#{tools}/#{part}", target)
    end
    @package = 'JobsByPubs/JobsSampleByPub'
    FileUtils.mkdir_p(["#{@project}/lib", "#{@project}/#{@package}/lib"])
    File.write("#{@project}/lib/main.dart", 'void main() {}')
    File.open("#{@project}/pubspec.yaml", 'a') { |f| f.puts "  sample:\n    path: #{@package}" }
    File.write("#{@project}/#{@package}/pubspec.yaml", <<~YAML)
      name: sample
      environment:
        sdk: ^3.14.0
      dependencies:
        material_ui: ^1.11.1
    YAML
    fragment = "environment:\n  sdk: '>=3.12.2 <4.0.0'\n  flutter: '>=3.44.9'\n"
    File.write("#{@project}/pubspec.ohos.yaml", fragment)
    File.write("#{@project}/#{@package}/pubspec.ohos.yaml", fragment + <<~YAML)
      dependencies:
        material_ui:
          path: ../../Scripts/Tools/HarmonyHost/compat/material_ui
    YAML
  end

  def test_machine_output_and_project_isolation
    split_project
    invoke('stable', 'launcher')
    assert_equal({ 'root' => @project, 'flutter' => "#{@stable}/bin/flutter" }, JSON.parse(@stdout))
    invoke('stable', 'devices', '--machine')
    assert_equal ['chrome'], JSON.parse(@stdout).map { |d| d.fetch('id') }
    invoke('ohos', 'launcher')
    result = JSON.parse(@stdout)
    root = result.fetch('root')
    refute_equal @project, root
    assert_equal "#{@ohos}/bin/flutter", result.fetch('flutter')
    assert File.identical?(@ohos, "#{root}/.fvm/flutter_sdk")
    assert_equal File.basename(@ohos), JSON.parse(File.read("#{root}/.fvmrc"))['flutter']
    refute File.exist?("#{@project}/ohos")
    refute File.exist?("#{root}/pubspec.lock")
    assert File.exist?("#{root}/ohos/entry/src/main/ets/entryability/JobsNativeDemoPlugin.ets")
    profile = JSON.parse(File.read("#{root}/ohos/build-profile.json5"))
    assert profile.dig('app', 'products', 0, 'buildOption', 'strictMode', 'useNormalizedOHMUrl')
    spec = YAML.load_file("#{root}/#{@package}/pubspec.yaml")
    assert_equal '>=3.12.2 <4.0.0', spec.dig('environment', 'sdk')
    assert_equal '^3.14.0', YAML.load_file("#{@project}/#{@package}/pubspec.yaml").dig('environment', 'sdk')
    assert File.exist?(File.expand_path(spec.dig('dependencies', 'material_ui', 'path'), "#{root}/#{@package}"))
    assert File.file?("#{root}/Scripts/Tools/HarmonyHost/compat/material_ui/lib/material_ui.dart")
    refute File.symlink?("#{root}/lib")
    File.write("#{root}/pubspec.lock", 'standalone')
    File.write("#{@project}/lib/main.dart", 'edited')
    @env['RUN_CWD'] = root
    @env['HDC_TARGETS'] = 'device-1'
    invoke('run', '-d', 'device-1', '-t', 'lib/main.dart')
    assert_equal 'edited', File.read("#{root}/lib/main.dart")
    assert_equal 'standalone', File.read("#{root}/pubspec.lock")
    refute @calls.any? { |call| call.include?('create') }
    assert_includes @calls, ['fvm', 'spawn', File.basename(@ohos), 'run', '-d', 'device-1', '-t', 'lib/main.dart']
    invoke('ohos', '--package', 'JobsSampleByPub', 'check')
    invoke('ohos', '--package', '..', 'check', code: nil)
  end

  def test_package_device_routing_keeps_special_characters_out_of_hvigor
    split_project
    sample = "#{@project}/#{@package}/example"
    target = 'lib/上拉&下拉 刷新.dart'
    FileUtils.mkdir_p("#{sample}/lib")
    File.write("#{sample}/#{target}", 'void main() {}')
    File.write("#{sample}/pubspec.yaml", "name: example\ndependencies:\n  sample:\n    path: ../\n")
    FileUtils.cp("#{@project}/pubspec.ohos.yaml", sample)
    invoke('ohos', '--package', 'JobsSampleByPub/example', 'launcher')
    root = JSON.parse(@stdout).fetch('root')
    assert File.identical?(@ohos, "#{root}/.fvm/flutter_sdk")
    @env['RUN_CWD'] = root
    @env['HDC_TARGETS'] = 'ohos1'
    invoke('run', '--package', 'JobsSampleByPub/example', '-d', 'ohos1', '-t', target)
    entry = @calls.find { |call| call[0..1] == %w[flutter run] }.last
    assert_match(/\Ajobs_target_[a-f0-9]+\.dart\z/, entry)
    assert_includes File.read("#{root}/#{entry}"), '%26'
    assert_equal 'void main() {}', File.read("#{root}/#{target}")
    @env['RUN_CWD'] = sample
    invoke('run', '--package', 'JobsSampleByPub/example', '-d', 'chrome', '-t', target)
    assert_includes @calls, ['fvm', 'flutter', 'run', '-d', 'chrome', '-t', target]
    invoke('ohos', 'run', '--target=../outside.dart', code: nil)
  end

  def test_new_harmony_baseline_keeps_native_pub_dependencies
    split_project
    constraints('3.44.0', '3.12.0')
    invoke('ohos', 'launcher')
    root = JSON.parse(@stdout).fetch('root')
    spec = YAML.load_file("#{root}/#{@package}/pubspec.yaml")
    assert_equal '^1.11.1', spec.dig('dependencies', 'material_ui')
    assert_equal '>=3.12.2 <4.0.0', spec.dig('environment', 'sdk')
  end

  def test_missing_or_invalid_package_overlay_cannot_fall_back_to_stable
    split_project
    diff = "#{@project}/#{@package}/pubspec.ohos.yaml"
    File.open(diff, 'a') { |f| f.puts 'name: replaced' }
    assert_includes invoke('ohos', 'check', code: nil), '不支持的专版字段'
    File.unlink(diff)
    assert_includes invoke('ohos', 'check', code: nil), 'JobsSampleByPub/pubspec.ohos.yaml'
  end

  def test_repository_has_a_profile_for_every_package_and_example
    project = File.expand_path('../../../..', __dir__)
    files = Dir.glob("#{project}/JobsByPubs/{*,*/example}/pubspec.yaml")
    refute_empty files
    [*files, "#{project}/pubspec.yaml"].each do |file|
      spec = YAML.safe_load(File.read(file))
      diff = YAML.safe_load(File.read(file.sub(/yaml\z/, 'ohos.yaml')))
      assert_equal %w[flutter sdk], diff.fetch('environment').keys.sort, file
      profile = JobsFlutter.harmony_spec(File.dirname(file), legacy: true)
      assert_equal spec.fetch('name'), profile.fetch('name')
      if spec.dig('flutter', 'plugin')
        platforms = profile.dig('flutter', 'plugin', 'platforms')
        assert_equal spec.dig('flutter', 'plugin', 'platforms').keys.sort, (platforms.keys - ['ohos']).sort
        klass = platforms.fetch('ohos').fetch('pluginClass')
        assert_includes File.read(File.join(File.dirname(file), 'ohos/index.ets')), klass
        assert File.file?(File.join(File.dirname(file), "ohos/src/main/ets/#{klass}.ets"))
      end
      (spec.fetch('dependencies', {}).keys & %w[material_ui cupertino_ui]).each do |ui|
        path = File.expand_path(diff.fetch('dependencies').fetch(ui).fetch('path'), File.dirname(file))
        assert_equal ui, YAML.load_file("#{path}/pubspec.yaml").fetch('name')
      end
    end
  end

  def test_only_reachable_harmony_plugins_override_each_package
    specs = JobsFlutter.packages.map do |dir|
      [dir, JobsFlutter.harmony_spec(File.join(JobsFlutter::ROOT, dir), legacy: true)]
    end.to_h
    configs = YAML.safe_load(File.read(File.join(JobsFlutter::ROOT, JobsFlutter::HARMONY_HOST, 'ohos_plugins.yaml')))
    fake = lambda do |config, workspace|
      base = File.join(workspace, config.fetch('commit'))
      config.fetch('packages').each do |name|
        dir = config['directory'] ? File.join(base, config['directory'], name) : base
        FileUtils.mkdir_p(dir)
        File.write(File.join(dir, 'pubspec.yaml'), "name: #{name}\n")
      end
      base
    end
    JobsFlutter.stub(:plugin_source, fake) { JobsFlutter.add_plugin_overrides(specs, @home) }
    specs.each_value do |spec|
      spec.fetch('dependencies', {}).each_key do |name|
        next unless configs.key?(name)

        assert spec.fetch('dependency_overrides').key?(name), "#{spec['name']} → #{name}"
      end
    end
    media = specs.fetch('JobsByPubs/JobsMediaGridByPub').fetch('dependency_overrides')
    assert media.key?('image_picker_ohos')
    assert media.key?('video_player_ohos')
    refresh = specs.fetch('JobsByPubs/JobsRefreshByPub/example').fetch('dependency_overrides')
    assert refresh.key?('audioplayers_ohos')
    assert refresh.key?('shared_preferences')
    assert refresh.key?('path_provider')
    refute specs.fetch('JobsByPubs/JobsSafetyGetValueByPub').key?('dependency_overrides')
  end

  def test_preview_only_has_no_release
    refs('3.50.3+ohos-0.0.1-pre', '3.47.9-ohos-0.0.1-canary', '3.47.7+ohos-1.0.0-beta')
    invoke('versions', code: nil)
  end

  def test_dirty_outdated_stable_sdk_is_preserved
    sdk(@stable, '3.47.7', '3.13.0', 'c' * 40, 'https://github.com/flutter/flutter.git')
    @env['SDK_CHANGES'] = ' M pubspec.lock'
    assert_includes invoke('stable', *DEVICE, code: nil), '改动'
    refute @calls.any? { |call| call.include?('upgrade') }
  end

  def test_new_machine_installs_and_binds_stable_without_pub_get
    File.unlink("#{@project}/.fvm/flutter_sdk")
    File.rename(@stable, "#{@home}/new-stable")
    invoke('stable', 'check')
    assert_includes @calls, %w[fvm install stable --skip-pub-get]
    assert_includes @calls, %w[fvm use stable --skip-pub-get]
    refute @calls.any? { |call| call.include?('upgrade') }
  end

  def test_clean_outdated_stable_is_upgraded_outside_project_and_rechecked
    File.rename(@stable, "#{@home}/new-stable")
    sdk(@stable, '3.47.7', '3.13.0', 'c' * 40, 'https://github.com/flutter/flutter.git')
    file = "#{@stable}/bin/cache/flutter.version.json"
    File.write(file, JSON.generate(JSON.parse(File.read(file)).merge('channel' => 'stable')))
    invoke('web', 'check')
    assert_includes @calls, %w[flutter upgrade]
    assert_equal STABLE, JSON.parse(File.read(file))['frameworkRevision']
    invoke('web', 'check')
    refute @calls.any? { |call| call.include?('upgrade') }
  end

  def test_ohos_cache_must_point_to_selected_commit
    sdk(@ohos, TAG, '3.12.2', 'e' * 40, 'https://gitcode.com/CPF-Flutter/flutter_flutter.git')
    invoke('ohos', '--version', code: nil)
    refute @calls.any? { |call| call.first == 'flutter' }
  end

  def test_cold_ohos_cache_is_published_once_by_commit
    File.rename(@ohos, "#{@home}/origin")
    invoke('ohos', 'sdk-path')
    assert_equal 1, @calls.count { |call| call[0..1] == %w[git clone] && call.include?(TAG) }
    assert_equal OHOS, JSON.parse(File.read("#{@ohos}/.jobs-harmony-source.json"))['commit']
    invoke('ohos', '--version', '--machine')
    assert_equal TAG, JSON.parse(@stdout)['frameworkVersion']
    refute @calls.any? { |call| call.include?('clone') }
  end

  def test_ohos_changed_tag_cannot_publish_wrong_commit
    File.rename(@ohos, "#{@home}/origin")
    File.write("#{@home}/refs", "#{'d' * 40}\trefs/tags/#{TAG}\n")
    invoke('ohos', 'sdk-path', code: nil)
    assert_empty Dir.children(File.dirname(@ohos))
    assert_empty Dir.children("#{@home}/鸿蒙 缓存/.locks")
  end

  def test_official_command_and_platform_alias_preserve_arguments_and_exit_code
    invoke('stable', 'check')
    @env['RUN_EXIT'] = '37'
    invoke('ios', *DEVICE, code: 37)
    assert_includes @calls, ['fvm', 'flutter', *DEVICE]
    assert_equal 1, @calls.count { |call| call == ['flutter', *DEVICE] }
    refute @calls.any? { |call| call.first == 'hdc' }
  end

  def test_ohos_sdk_inspection_works_despite_project_constraints
    invoke('ohos', '--version')
    invoke('ohos', 'sdk-path')
    assert_equal "#{@ohos}/bin/flutter\n", @stdout
    invoke('ohos', 'check', code: nil)
    FileUtils.mkdir_p("#{@project}/ohos")
    invoke('ohos', *DEVICE, code: nil)
  end

  def test_standalone_host_uses_its_own_constraints_and_working_directory
    host = "#{@home}/验收 宿主"
    FileUtils.mkdir_p("#{host}/ohos")
    File.write("#{host}/pubspec.yaml", <<~YAML)
      name: jobs_harmony_native_demo
      environment:
        sdk: '>=3.10.0 <4.0.0'
      dependencies:
        flutter:
          sdk: flutter
    YAML
    @env['RUN_CWD'] = host
    invoke('ohos', '--host', host, *DEVICE)
    assert_includes @calls, ['fvm', 'spawn', "custom_jobs_ohos_#{OHOS}", *DEVICE]
  end

  def test_ohos_run_requires_host_and_hap_support_then_uses_isolated_sdk
    constraints('3.41.0', '3.11.0')
    assert_includes invoke('ohos', *DEVICE, code: nil), 'ohos/'
    FileUtils.mkdir_p("#{@project}/ohos")
    @env['BUILD_HELP'] = 'apk   Build Android APK'
    assert_includes invoke('ohos', *DEVICE, code: nil), 'hap'
    @env.delete('BUILD_HELP')
    invoke('ohos', *DEVICE)
    assert_includes @calls, ['fvm', 'spawn', "custom_jobs_ohos_#{OHOS}", *DEVICE]
    assert_equal 1, @calls.count { |call| call == ['flutter', *DEVICE] }
  end

  def test_local_package_dart_requirement_blocks_ohos_even_if_root_is_compatible
    constraints('3.41.0', '3.11.0')
    FileUtils.mkdir_p(["#{@project}/ohos", "#{@project}/JobsByPubs/local"])
    File.open("#{@project}/pubspec.yaml", 'a') { |f| f.puts "  local:\n    path: ./JobsByPubs/local" }
    File.write("#{@project}/JobsByPubs/local/pubspec.yaml", "name: local\nenvironment:\n  sdk: ^3.14.0\n")
    assert_includes invoke('ohos', *DEVICE, code: nil), 'JobsByPubs/local/pubspec.yaml'
  end

  def test_build_commands_cannot_cross_platforms
    constraints('3.41.0', '3.11.0')
    FileUtils.mkdir_p("#{@project}/ohos")
    [%w[stable build hap], %w[ohos build apk]].each do |args|
      invoke(*args, code: nil)
      refute @calls.any? { |call| call.first == 'fvm' && call.include?('build') }
    end
  end

  def test_build_without_target_chooses_sdk_by_artifact
    constraints('3.41.0', '3.11.0')
    FileUtils.mkdir_p("#{@project}/ohos")
    %w[hap app].each do |artifact|
      invoke('build', artifact, '--debug')
      assert_includes @calls, ['fvm', 'spawn', "custom_jobs_ohos_#{OHOS}", 'build', artifact, '--debug']
    end
    invoke('build', 'apk')
    assert_includes @calls, %w[fvm flutter build apk]
  end

  def test_run_without_target_matches_only_full_hdc_device_ids
    constraints('3.41.0', '3.11.0')
    FileUtils.mkdir_p("#{@project}/ohos")
    @env['HDC_TARGETS'] = "device-10\ndevice-20"
    invoke('run', '-d', 'device-10')
    assert_includes @calls, ['fvm', 'spawn', "custom_jobs_ohos_#{OHOS}", 'run', '-d', 'device-10']
    invoke('run', '-d', 'device-1')
    assert_includes @calls, %w[fvm flutter run -d device-1]
  end

  def test_leading_options_cannot_bypass_version_and_platform_guards
    [%w[stable -v upgrade], %w[stable --verbose build hap]].each do |args|
      invoke(*args, code: nil)
      refute @calls.any? { |call| call[0..1] == %w[fvm flutter] }
    end
  end

  def test_rejects_unknown_platform_before_running
    invoke('bad-platform', *DEVICE, code: nil)
  end
end

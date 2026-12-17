Pod::Spec.new do |spec|
  spec.name             = 'jobs_mobile_db'
  spec.version          = '0.1.0-dev'
  spec.summary          = 'JobsMobileDB offline message example for Flutter.'
  spec.homepage         = 'https://github.com/JobsKits/JobsIM'
  spec.license          = { :type => 'Apache-2.0', :file => '../LICENSE' }
  spec.author           = { 'Jobs' => 'lg295060456@gmail.com' }
  spec.platform         = :ios, '13.0'
  spec.requires_arc     = true
  spec.source           = { :path => '.' }
  spec.static_framework = true
  spec.vendored_frameworks = 'Frameworks/JobsMobileDB.xcframework'
  spec.libraries = ['c++']
  spec.dependency 'Flutter'

  # Dart 按名称查找这两个符号，避免链接器将它们当作未使用代码移除。
  spec.user_target_xcconfig = {
    'OTHER_LDFLAGS' => '$(inherited) -Wl,-u,_jmdb_demo_run -Wl,-u,_jmdb_demo_release'
  }
end

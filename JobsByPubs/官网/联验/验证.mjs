import {execFileSync} from 'node:child_process'
import {cpSync,existsSync,mkdirSync,mkdtempSync,readFileSync,rmSync,writeFileSync} from 'node:fs'
import {tmpdir,homedir} from 'node:os'
import {join,resolve} from 'node:path'

// 将包源码副本装入独立的 Flutter iOS 应用，不改写原工程依赖与模拟器配置。
// 用法：node 验证.mjs <已启动的 iOS 模拟器 UDID>
const device=process.argv[2]
if(process.argv.length!==3||!/^[\da-f]{8}(?:-[\da-f]{4}){3}-[\da-f]{12}$/i.test(device||'')){
  throw Error('请指定已启动的 iOS 模拟器 UDID')
}
const devices=JSON.parse(execFileSync('xcrun',['simctl','list','devices','booted','-j'])).devices
if(!Object.entries(devices).some(([os,list])=>os.includes('iOS')&&list.some(item=>item.udid===device))){
  throw Error('未找到对应的已启动 iOS 模拟器')
}
const pubs=resolve(import.meta.dirname,'../..')
const pinned=join(pubs,'../.fvm/flutter_sdk/bin/flutter')
const flutter=existsSync(pinned)?pinned:'flutter'
const scratch=mkdtempSync(join(tmpdir(),'jobs-pub-integration-'))
const work=join(scratch,'jobs_pub_probe')
function run(cwd,...args){
  execFileSync(flutter,['--no-version-check',...args],{
    cwd,
    stdio:'inherit',
    env:{...process.env,COCOAPODS_DISABLE_STATS:'true'}
  })
}
const names=[
  'AdaptiveUI','AdvancedList','ContactIndex','DemoFoundation','FlutterUtils','GetX',
  'InteractiveGeometry','LabRuntime','MediaGrid','MediaSourceSheet','PlatformLab',
  'ProfileInteractions','Refresh','Runners','SafetyGetValue'
]
try{
  run(scratch,'--version')
  run(scratch,'create','--no-pub','--platforms=ios','--org','dev.jobskits','--empty','jobs_pub_probe')
  let manifest=`name: jobs_pub_probe
publish_to: none
version: 1.0.0+1
environment:
  sdk: ^3.14.0
flutter:
  uses-material-design: true
  assets:
    - sample.png
dev_dependencies:
  integration_test:
    sdk: flutter
  flutter_test:
    sdk: flutter
dependencies:
  flutter:
    sdk: flutter
  get: ^4.7.3
  material_ui: ^1.11.1
`
  for(const name of names){
    const folder='Jobs'+name+'ByPub'
    const path=join(work,'JobsByPubs',folder)
    mkdirSync(path,{recursive:true})
    for(const item of ['pubspec.yaml','lib','assets','ios','LICENSE']){
      const input=join(pubs,folder,item)
      if(existsSync(input))cpSync(input,join(path,item),{recursive:true,filter:f=>!/(\/(?:Pods|build|\.symlinks|\.dart_tool|\.git|DerivedData|node_modules)$)/.test(f)})
    }
    const id=readFileSync(join(path,'pubspec.yaml'),'utf8').match(/^name:\s*(\w+)/m)?.[1]
    if(!id)throw Error('缺少包名 '+folder)
    manifest+='  '+id+':\n    path: JobsByPubs/'+folder+'\n'
  }
  writeFileSync(join(work,'pubspec.yaml'),manifest)
  cpSync(join(work,'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png'),join(work,'sample.png'))
  // 只在本地宿主已有相同版本时复用依赖副本，避免重新拉取源码。
  const pods=join(pubs,'../ios/Pods')
  const pins=[
    ['HaishinKit','2.0.9','e/e/0'],
    ['Logboard','2.5.0','5/1/0'],
  ]
  const lock=join(pubs,'../ios/Podfile.lock')
  const podTemplate=join(pubs,'../.fvm/flutter_sdk/packages/flutter_tools/templates/cocoapods/Podfile-ios')
  const repo=join(homedir(),'.cocoapods/repos/trunk/Specs')
  const localPins=[]
  for(const [name,version,shard] of pins){
    const spec=join(repo,shard,name,version,name+'.podspec.json')
    if(!existsSync(join(pods,name))||!existsSync(spec)||!existsSync(lock)||
        !readFileSync(lock,'utf8').includes('  - '+name+' ('+version+')'))continue
    const target=join(work,'ios','Local',name)
    cpSync(join(pods,name),target,{recursive:true})
    cpSync(spec,join(target,name+'.podspec.json'))
    localPins.push("  pod '"+name+"', :path => 'Local/"+name+"'")
  }
  if(localPins.length&&existsSync(podTemplate)){
    const source=readFileSync(podTemplate,'utf8')
    writeFileSync(join(work,'ios/Podfile'),source.replace(
      "target 'Runner' do",
      "target 'Runner' do\n"+localPins.join('\n')
    ))
  }
  const target='integration_test/pub_test.dart'
  mkdirSync(join(work,'integration_test'))
  cpSync(join(import.meta.dirname,'组件联验.dart'),join(work,target))
  run(work,'pub','get','--offline')
  run(work,'test','--no-pub','-d',device,'--reporter=expanded',target)
}finally{
  rmSync(scratch,{recursive:true,force:true})
}

#!/usr/bin/env python3
"""Generate Xcode project for Keywi iOS app."""
import os
import uuid

def gen_id():
    return uuid.uuid4().hex[:24].upper()

os.chdir(os.path.dirname(os.path.abspath(__file__)))

swift_files = []
for root, dirs, files in os.walk('.'):
    if '.xcodeproj' in root:
        continue
    for f in sorted(files):
        if f.endswith('.swift'):
            path = os.path.relpath(os.path.join(root, f), '.')
            swift_files.append(path)

main_files = sorted([f for f in swift_files if not f.startswith('KeywiWidget/')])
widget_files = sorted([f for f in swift_files if f.startswith('KeywiWidget/')])

# IDs
ids = {}
def gid(name):
    if name not in ids:
        ids[name] = gen_id()
    return ids[name]

PROJECT = gid('project')
ROOT = gid('root')
PRODUCTS = gid('products')
MAIN_GROUP = gid('main_group')
WIDGET_GROUP = gid('widget_group')
RESOURCES_GROUP = gid('resources')
MAIN_TARGET = gid('main_target')
WIDGET_TARGET = gid('widget_target')
MAIN_PRODUCT = gid('main_product')
WIDGET_PRODUCT = gid('widget_product')
MAIN_SOURCES = gid('main_sources')
WIDGET_SOURCES = gid('widget_sources')
MAIN_RESOURCES = gid('main_resources')
FRAMEWORKS = gid('frameworks')
EMBED = gid('embed')
MAIN_CONFIG_LIST = gid('main_config_list')
WIDGET_CONFIG_LIST = gid('widget_config_list')
PROJECT_CONFIG_LIST = gid('project_config_list')
DEBUG = gid('debug')
RELEASE = gid('release')
MAIN_DEBUG = gid('main_debug')
MAIN_RELEASE = gid('main_release')
WIDGET_DEBUG = gid('widget_debug')
WIDGET_RELEASE = gid('widget_release')

for f in swift_files:
    gid(f'file_{f}')
    gid(f'build_{f}')

ASSETS = gid('assets')
ASSETS_BUILD = gid('assets_build')
LOCALIZABLE = gid('localizable')
LOCALIZABLE_BUILD = gid('localizable_build')
PRIVACY = gid('privacy')
PRIVACY_BUILD = gid('privacy_build')
EMBED_BUILD = gid('embed_build')

# Group hierarchy
def ensure_group(path):
  parts = path.split('/')
  for i in range(len(parts)):
    p = '/'.join(parts[:i+1])
    gid(f'group_{p}')

for f in main_files:
  d = os.path.dirname(f)
  if d:
    ensure_group(d)
ensure_group('KeywiWidget')

def group_block(path, name, children):
  gid_val = gid(f'group_{path}') if path else MAIN_GROUP
  lines = [f'\t\t{gid_val} /* {name} */ = {{', '\t\t\tisa = PBXGroup;', '\t\t\tchildren = (']
  for c in children:
    lines.append(f'\t\t\t\t{c},')
  lines.append('\t\t\t);')
  if path and path != 'Keywi':
    lines.append(f'\t\t\tpath = {os.path.basename(path)};')
  elif path == 'Keywi':
    lines.append('\t\t\tpath = Keywi;')
  lines.append('\t\t\tsourceTree = "<group>";')
  lines.append('\t\t};')
  return '\n'.join(lines)

# Build group tree bottom-up
group_defs = []

# Leaf groups with files
all_dirs = set()
for f in main_files:
  d = os.path.dirname(f)
  while d:
    all_dirs.add(d)
    d = os.path.dirname(d)

for d in sorted(all_dirs, key=lambda x: -x.count('/')):
  name = os.path.basename(d)
  children = []
  # subdirs
  for sub in sorted(all_dirs):
    if os.path.dirname(sub) == d:
      children.append(f'{gid(f"group_{sub}")} /* {os.path.basename(sub)} */')
  # files
  for f in main_files:
    if os.path.dirname(f) == d:
      children.append(f'{gid(f"file_{f}")} /* {os.path.basename(f)} */')
  if d == 'Keywi/Resources':
    children.extend([
      f'{ASSETS} /* Assets.xcassets */',
      f'{LOCALIZABLE} /* Localizable.xcstrings */',
      f'{PRIVACY} /* PrivacyInfo.xcprivacy */',
    ])
  group_defs.append(group_block(d, name, children))

# Widget group
widget_children = [f'{gid(f"file_{f}")} /* {os.path.basename(f)} */' for f in widget_files]
group_defs.append(group_block('KeywiWidget', 'KeywiWidget', widget_children))

# Root
root_children = [
  f'{gid("group_Keywi")} /* Keywi */',
  f'{gid("group_KeywiWidget")} /* KeywiWidget */',
  f'{PRODUCTS} /* Products */',
]
group_defs.append(f'\t\t{ROOT} = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n\t\t\t\t' + ',\n\t\t\t\t'.join(root_children) + ',\n\t\t\t);\n\t\t\tsourceTree = "<group>";\n\t\t}};')

group_defs.append(f'\t\t{PRODUCTS} /* Products */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n\t\t\t\t{MAIN_PRODUCT} /* Keywi.app */,\n\t\t\t\t{WIDGET_PRODUCT} /* KeywiWidget.appex */,\n\t\t\t);\n\t\t\tname = Products;\n\t\t\tsourceTree = "<group>";\n\t\t}};')

out = []
out.append('// !$*UTF8*$!')
out.append('{')
out.append('\tarchiveVersion = 1;')
out.append('\tclasses = {};')
out.append('\tobjectVersion = 56;')
out.append('\tobjects = {')

# Build files
out.append('/* Begin PBXBuildFile section */')
for f in swift_files:
  out.append(f'\t\t{gid(f"build_{f}")} /* {os.path.basename(f)} in Sources */ = {{isa = PBXBuildFile; fileRef = {gid(f"file_{f}")} /* {os.path.basename(f)} */; }};')
out.append(f'\t\t{ASSETS_BUILD} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {ASSETS} /* Assets.xcassets */; }};')
out.append(f'\t\t{LOCALIZABLE_BUILD} /* Localizable.xcstrings in Resources */ = {{isa = PBXBuildFile; fileRef = {LOCALIZABLE} /* Localizable.xcstrings */; }};')
out.append(f'\t\t{PRIVACY_BUILD} /* PrivacyInfo.xcprivacy in Resources */ = {{isa = PBXBuildFile; fileRef = {PRIVACY} /* PrivacyInfo.xcprivacy */; }};')
out.append(f'\t\t{EMBED_BUILD} /* KeywiWidget.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {WIDGET_PRODUCT} /* KeywiWidget.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};')
out.append('/* End PBXBuildFile section */')

# File references
out.append('/* Begin PBXFileReference section */')
out.append(f'\t\t{MAIN_PRODUCT} /* Keywi.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = Keywi.app; sourceTree = BUILT_PRODUCTS_DIR; }};')
out.append(f'\t\t{WIDGET_PRODUCT} /* KeywiWidget.appex */ = {{isa = PBXFileReference; explicitFileType = "wrapper.app-extension"; includeInIndex = 0; path = KeywiWidget.appex; sourceTree = BUILT_PRODUCTS_DIR; }};')
for f in swift_files:
  out.append(f'\t\t{gid(f"file_{f}")} /* {os.path.basename(f)} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {os.path.basename(f)}; sourceTree = "<group>"; }};')
out.append(f'\t\t{ASSETS} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = "<group>"; }};')
out.append(f'\t\t{LOCALIZABLE} /* Localizable.xcstrings */ = {{isa = PBXFileReference; lastKnownFileType = text.json.xcstrings; path = Localizable.xcstrings; sourceTree = "<group>"; }};')
out.append(f'\t\t{PRIVACY} /* PrivacyInfo.xcprivacy */ = {{isa = PBXFileReference; lastKnownFileType = text.xml; path = PrivacyInfo.xcprivacy; sourceTree = "<group>"; }};')
out.append('/* End PBXFileReference section */')

out.append(f'\t\t{FRAMEWORKS} /* Frameworks */ = {{isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0; }};')
out.append(f'\t\t{EMBED} /* Embed Foundation Extensions */ = {{isa = PBXCopyFilesBuildPhase; buildActionMask = 2147483647; dstPath = ""; dstSubfolderSpec = 13; files = ({EMBED_BUILD} /* KeywiWidget.appex in Embed Foundation Extensions */, ); name = "Embed Foundation Extensions"; runOnlyForDeploymentPostprocessing = 0; }};')

out.append('/* Begin PBXGroup section */')
out.extend(group_defs)
out.append('/* End PBXGroup section */')

# Targets
out.append('/* Begin PBXNativeTarget section */')
out.append(f'\t\t{MAIN_TARGET} /* Keywi */ = {{isa = PBXNativeTarget; buildConfigurationList = {MAIN_CONFIG_LIST}; buildPhases = ({MAIN_SOURCES}, {FRAMEWORKS}, {MAIN_RESOURCES}, {EMBED}); buildRules = (); dependencies = (); name = Keywi; productName = Keywi; productReference = {MAIN_PRODUCT}; productType = "com.apple.product-type.application"; }};')
out.append(f'\t\t{WIDGET_TARGET} /* KeywiWidget */ = {{isa = PBXNativeTarget; buildConfigurationList = {WIDGET_CONFIG_LIST}; buildPhases = ({WIDGET_SOURCES}); buildRules = (); dependencies = (); name = KeywiWidget; productName = KeywiWidget; productReference = {WIDGET_PRODUCT}; productType = "com.apple.product-type.app-extension"; }};')
out.append('/* End PBXNativeTarget section */')

out.append(f'\t\t{PROJECT} /* Project object */ = {{isa = PBXProject; attributes = {{BuildIndependentTargetsInParallel = 1; LastSwiftUpdateCheck = 1600; LastUpgradeCheck = 1600;}}; buildConfigurationList = {PROJECT_CONFIG_LIST}; compatibilityVersion = "Xcode 14.0"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, de, Base); mainGroup = {ROOT}; productRefGroup = {PRODUCTS}; projectDirPath = ""; projectRoot = ""; targets = ({MAIN_TARGET}, {WIDGET_TARGET}); }};')

out.append(f'\t\t{MAIN_RESOURCES} /* Resources */ = {{isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = ({ASSETS_BUILD}, {LOCALIZABLE_BUILD}, {PRIVACY_BUILD}); runOnlyForDeploymentPostprocessing = 0; }};')

out.append(f'\t\t{MAIN_SOURCES} /* Sources */ = {{isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = ({", ".join(f"{gid(f'build_{f}')} /* {os.path.basename(f)} in Sources */" for f in main_files)}); runOnlyForDeploymentPostprocessing = 0; }};')
out.append(f'\t\t{WIDGET_SOURCES} /* Sources */ = {{isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = ({", ".join(f"{gid(f'build_{f}')} /* {os.path.basename(f)} in Sources */" for f in widget_files)}); runOnlyForDeploymentPostprocessing = 0; }};')

main_settings = '''ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon; CLANG_ENABLE_MODULES = YES; CODE_SIGN_STYLE = Automatic; CURRENT_PROJECT_VERSION = 1; ENABLE_PREVIEWS = YES; GENERATE_INFOPLIST_FILE = YES; INFOPLIST_FILE = Keywi/Info.plist; INFOPLIST_KEY_CFBundleDisplayName = Keywi; INFOPLIST_KEY_LSApplicationCategoryType = "public.app-category.business"; INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES; INFOPLIST_KEY_UILaunchScreen_Generation = YES; IPHONEOS_DEPLOYMENT_TARGET = 17.0; LD_RUNPATH_SEARCH_PATHS = ("$(inherited)", "@executable_path/Frameworks"); MARKETING_VERSION = 1.0.0; PRODUCT_BUNDLE_IDENTIFIER = app.keywi.ios; PRODUCT_NAME = "$(TARGET_NAME)"; SDKROOT = iphoneos; SUPPORTED_PLATFORMS = "iphoneos iphonesimulator"; SWIFT_EMIT_LOC_STRINGS = YES; SWIFT_STRICT_CONCURRENCY = complete; SWIFT_VERSION = 5.0; TARGETED_DEVICE_FAMILY = "1,2";'''

widget_settings = '''CODE_SIGN_STYLE = Automatic; CURRENT_PROJECT_VERSION = 1; GENERATE_INFOPLIST_FILE = YES; INFOPLIST_KEY_CFBundleDisplayName = KeywiWidget; IPHONEOS_DEPLOYMENT_TARGET = 17.0; LD_RUNPATH_SEARCH_PATHS = ("$(inherited)", "@executable_path/Frameworks", "@executable_path/../../Frameworks"); MARKETING_VERSION = 1.0.0; PRODUCT_BUNDLE_IDENTIFIER = app.keywi.ios.widget; PRODUCT_NAME = "$(TARGET_NAME)"; SDKROOT = iphoneos; SKIP_INSTALL = YES; SWIFT_EMIT_LOC_STRINGS = YES; SWIFT_VERSION = 5.0; TARGETED_DEVICE_FAMILY = "1,2";'''

def config(cid, name, settings):
  pairs = [f'{k.strip()} = {v.strip()};' for k, v in [s.split('=', 1) for s in settings.split(';') if '=' in s]]
  return f'\t\t{cid} /* {name} */ = {{isa = XCBuildConfiguration; buildSettings = {{{" ".join(pairs)}}}; name = {name};}};'

out.append(config(DEBUG, 'Debug', 'ALWAYS_SEARCH_USER_PATHS = NO; SWIFT_OPTIMIZATION_LEVEL = "-Onone";'))
out.append(config(RELEASE, 'Release', 'ALWAYS_SEARCH_USER_PATHS = NO; SWIFT_COMPILATION_MODE = wholemodule;'))
out.append(config(MAIN_DEBUG, 'Debug', main_settings))
out.append(config(MAIN_RELEASE, 'Release', main_settings))
out.append(config(WIDGET_DEBUG, 'Debug', widget_settings))
out.append(config(WIDGET_RELEASE, 'Release', widget_settings))

out.append(f'\t\t{PROJECT_CONFIG_LIST} = {{isa = XCConfigurationList; buildConfigurations = ({DEBUG}, {RELEASE}); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;}};')
out.append(f'\t\t{MAIN_CONFIG_LIST} = {{isa = XCConfigurationList; buildConfigurations = ({MAIN_DEBUG}, {MAIN_RELEASE}); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;}};')
out.append(f'\t\t{WIDGET_CONFIG_LIST} = {{isa = XCConfigurationList; buildConfigurations = ({WIDGET_DEBUG}, {WIDGET_RELEASE}); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;}};')

out.append('\t};')
out.append(f'\trootObject = {PROJECT};')
out.append('}')

os.makedirs('Keywi.xcodeproj', exist_ok=True)
with open('Keywi.xcodeproj/project.pbxproj', 'w') as f:
  f.write('\n'.join(out))

os.makedirs('Keywi.xcodeproj/xcshareddata/xcschemes', exist_ok=True)
with open('Keywi.xcodeproj/xcshareddata/xcschemes/Keywi.xcscheme', 'w') as f:
  f.write(f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="1600" version="1.7">
   <BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{MAIN_TARGET}" BuildableName="Keywi.app" BlueprintName="Keywi" ReferencedContainer="container:Keywi.xcodeproj"/>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle="0">
      <BuildableProductRunnable runnableDebuggingMode="0">
         <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{MAIN_TARGET}" BuildableName="Keywi.app" BlueprintName="Keywi" ReferencedContainer="container:Keywi.xcodeproj"/>
      </BuildableProductRunnable>
   </LaunchAction>
</Scheme>''')

print('Generated Keywi.xcodeproj')

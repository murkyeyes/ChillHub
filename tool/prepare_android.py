"""Materialize Android scaffolding from the downloaded Flutter 3.50 template."""
from pathlib import Path
import shutil
root=Path(__file__).resolve().parents[1]
templates=root/'.tools/flutter/packages/flutter_tools/templates/app'
dest=root/'android'
dest.mkdir(exist_ok=True)
common=templates/'android.tmpl'
for source in (common/'app/src/main/res').rglob('*'):
    if source.is_file():
        target=dest/'app/src/main/res'/source.relative_to(common/'app/src/main/res')
        target.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(source,target)
for source,target in [(templates/'android-kotlin.tmpl/build.gradle.kts.tmpl',dest/'build.gradle.kts'),(templates/'android-kotlin.tmpl/app/build.gradle.kts.tmpl',dest/'app/build.gradle.kts'),(common/'settings.gradle.kts.tmpl',dest/'settings.gradle.kts'),(common/'gradle.properties.tmpl',dest/'gradle.properties')]:
    text=source.read_text(encoding='utf-8').replace('{{androidIdentifier}}','vn.chillhub.app').replace('{{agpVersion}}','9.3.1').replace('{{kotlinVersion}}','2.4.20').replace('minSdk = flutter.minSdkVersion','minSdk = 29')
    target.parent.mkdir(parents=True,exist_ok=True)
    target.write_text(text,encoding='utf-8')
wrapper=dest/'gradle/wrapper';wrapper.mkdir(parents=True,exist_ok=True)
(wrapper/'gradle-wrapper.properties').write_text('distributionBase=GRADLE_USER_HOME\ndistributionPath=wrapper/dists\nzipStoreBase=GRADLE_USER_HOME\nzipStorePath=wrapper/dists\ndistributionUrl=https\\://services.gradle.org/distributions/gradle-9.5.0-all.zip\n',encoding='utf-8')
print('Android template materialized. Gradle wrapper scripts/JAR supplied separately.')

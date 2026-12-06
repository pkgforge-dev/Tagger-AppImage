# Upstream's AUR package (tagger) builds with `dotnet cake`, which needs the
# NickvisionApps/CakeScripts submodule. That repository was deleted, so the AUR
# package no longer builds for anyone. Tagger is packaged here from source with
# `dotnet publish` instead, installing the same layout as before.
pkgname=tagger
_app_id=org.nickvision.tagger
pkgver=2024.6.0
pkgrel=3
pkgdesc="An easy-to-use music tag (metadata) editor"
arch=('x86_64' 'aarch64')
url="https://github.com/NickvisionApps/Tagger"
license=('GPL-3.0-or-later')
depends=(
  'chromaprint'
  'dotnet-runtime-8.0'
  'ffmpeg'
  'gtk4'
  'libadwaita'
  'webp-pixbuf-loader'
)
makedepends=(
  'blueprint-compiler'
  'dotnet-sdk-8.0'
  'gettext'
  'git'
)
optdepends=('yelp: in-app help')
conflicts=('nickvision-tagger')
source=("git+https://github.com/NickvisionApps/Tagger.git#tag=$pkgver-1")
sha256sums=('SKIP')

build() {
  cd Tagger

  case "$CARCH" in
    x86_64) _rid=linux-x64 ;;
    aarch64) _rid=linux-arm64 ;;
  esac

  dotnet publish NickvisionTagger.GNOME/NickvisionTagger.GNOME.csproj \
    --configuration Release \
    --runtime "$_rid" \
    --self-contained false \
    --output publish
}

package() {
  cd Tagger

  install -dm755 "$pkgdir/usr/lib/$_app_id"
  cp -dr --no-preserve=ownership publish/. "$pkgdir/usr/lib/$_app_id/"

  # The app loads its GResource from <prefix>/share/<app-id>
  install -Dm644 "$pkgdir/usr/lib/$_app_id/$_app_id.gresource" \
    "$pkgdir/usr/share/$_app_id/$_app_id.gresource"
  rm -f "$pkgdir/usr/lib/$_app_id/$_app_id.gresource"

  for _icon in org.nickvision.tagger org.nickvision.tagger-devel; do
    install -Dm644 "NickvisionTagger.Shared/Resources/$_icon.svg" \
      "$pkgdir/usr/share/icons/hicolor/scalable/apps/$_icon.svg"
  done
  install -Dm644 NickvisionTagger.Shared/Resources/$_app_id-symbolic.svg \
    "$pkgdir/usr/share/icons/hicolor/symbolic/apps/$_app_id-symbolic.svg"

  install -dm755 "$pkgdir/usr/bin" "$pkgdir/usr/share/applications" "$pkgdir/usr/share/metainfo"
  sed -e "s|@EXEC@|dotnet /usr/lib/$_app_id/NickvisionTagger.GNOME.dll|g" \
    NickvisionTagger.Shared/Linux/$_app_id.in > "$pkgdir/usr/bin/$_app_id"
  chmod 755 "$pkgdir/usr/bin/$_app_id"
  ln -s "$_app_id" "$pkgdir/usr/bin/$pkgname"

  msgfmt --desktop \
    --template=NickvisionTagger.Shared/Linux/$_app_id.desktop.in \
    -d NickvisionTagger.Shared/Resources/po \
    -o "$pkgdir/usr/share/applications/$_app_id.desktop"
  sed -i "s|@EXEC@|/usr/bin/$_app_id|g" "$pkgdir/usr/share/applications/$_app_id.desktop"

  sed -e 's|@PROJECT@|NickvisionTagger.GNOME|g' \
    NickvisionTagger.Shared/Linux/$_app_id.metainfo.xml.in \
    > "$pkgdir/usr/share/metainfo/$_app_id.metainfo.xml"

  for _lang in NickvisionTagger.Shared/Docs/yelp/*; do
    [ -d "$_lang" ] || continue
    install -d "$pkgdir/usr/share/help/${_lang##*/}/tagger"
    cp -dr --no-preserve=ownership "$_lang/." "$pkgdir/usr/share/help/${_lang##*/}/tagger/"
  done
}

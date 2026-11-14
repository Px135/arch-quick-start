# Maintainer: Px135
# Contact: Px135@proton.me
pkgname=arch-quick-start
pkgver=1.0.0
pkgrel=1
pkgdesc="Instalador rapido, ligero y seleccionable para Arch Linux (juegos, oficina, diseno, streaming y mas)"
arch=('any')
url="https://github.com/Px135/arch-quick-start"
license=('MIT')
depends=('bash' 'dialog' 'sudo')
source=("$pkgname-$pkgver.tar.gz::$url/archive/refs/tags/v$pkgver.tar.gz")
sha256sums=('SKIP')

package() {
    install -Dm755 "$srcdir/$pkgname-$pkgver/arch-quick-start.bash" "$pkgdir/usr/bin/arch-start"
    install -Dm644 "$srcdir/$pkgname-$pkgver/LICENSE" "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}

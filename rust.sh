#!/usr/bin/env bash
. share/functions.sh
: "${OS[distribution]:?}"

shopt -s -o errexit nounset
PATH="${HOME}/.cargo/bin:${HOME}/.local/bin:${PATH}"

current=$(maybe rustup --version ||:)
version='1.29.3'

case "${current}" in "rustup ${version}"*) ;; *)
	case "${OS[distribution]}" in
		'macOS') install_packages 'rustup' ;;
		*)
			build="${OS[machine]}-unknown-${OS[kernel],,}-musl"

			case "${build}" in
				'aarch64-unknown-linux-musl') checksum='sha256:956deacdc27ab82ae7ac821d5d3e9e95e4795d476d17efe99743bb8531ca1031' ;;
				'x86_64-unknown-linux-musl')  checksum='sha256:1552169aba2836777136ccff7a381e95c17233b5d8250cd5e10ae3cb971bfcfc' ;;
				*) error "missing checksum for ${build}" ;;
			esac

			remote_file "/tmp/rustup-init-${version}" \
				"https://static.rust-lang.org/rustup/archive/${version}/${build}/rustup-init" \
				"${checksum}"

			install_file /tmp/rustup-init "/tmp/rustup-init-${version}"
			/tmp/rustup-init --no-modify-path -y
			rm /tmp/rustup-init
			;;
	esac
esac

# https://github.com/pgcentralfoundation/pgrx#system-requirements
case "${OS[distribution]}" in
	'debian'|'ubuntu') install_packages 'bison' 'clang' 'flex' 'libclang-dev' 'libreadline-dev' 'libicu-dev' 'llvm' 'pkgconf' 'zlib1g-dev' ;;
	'fedora'|'rhel') install_packages 'clang' 'llvm' ;;
	*) ;;
esac

rustup component add cargo clippy llvm-tools rust-analyzer rustfmt
rustup update

# cargo install --locked cargo-deny cargo-nextest cargo-pgrx

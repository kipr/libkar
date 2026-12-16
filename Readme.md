# libkar

libkar is an extremely simple Qt based keyed archiver for usage by the KISS IDE suite of applications. This is a separate library because it is used as a data interchange format between applications in the suite.

# Requirements

* Qt 6
* CMake 3.5

# Building

## Cross-compile to the Wombat (Raspberry Pi 3b+)

Local build, tested on Debian 13:

```sh
sudo dpkg --add-architecture arm64
sudo apt update
sudo apt install make cmake dpkg-dev file gcc-aarch64-linux-gnu g++-aarch64-linux-gnu qt6-base-dev:arm64
cmake -Bbuild -DCMAKE_TOOLCHAIN_FILE=toolchain/aarch64-linux-gnu.cmake .
cmake --build build -j "$(nproc)"
```

Build with Docker:

```sh
docker build --target builder -t libkar-builder .
docker run --rm --user "$(id -u):$(id -g)" --mount "type=bind,source=$PWD,target=/src" \
  --workdir /src libkar-builder sh -ec '
    cmake -S . -B build/ci -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_TOOLCHAIN_FILE=toolchain/aarch64-linux-gnu.cmake
    cmake --build build/ci --parallel
    DEB_HOST_ARCH=arm64 cpack -G DEB --config build/ci/CPackConfig.cmake -B build/deb
  '
```

## OS X and Linux

Run the follow shell commands in the terminal.  If the last command fails, you may need to elevate prileges.  In Debian/Ubuntu systems, replace `make install` with `sudo make install`.

```shell
cd libkar
mkdir build
cd build
cmake ..
make
make install
```

## Windows

1. Clone this repository into `<dir>\libkar`.
2. Configure it and generate the makefiles with cmake. Set the build directory to `<dir>\libkar\build`.
3. Open `<dir>\libkar\build\libkar.sln` with Visual Studio
4. Build the `INSTALL` project

The binaries/includes/libraries are installed into `<dir>\prefix`

# Debian releases for Wombat

The [Debian package workflow](.github/workflows/debian-package.yml) builds on
pull requests and pushes to `master`. It uploads an `arm64` `.deb` tests
installation on Debian 13 arm64. A `v`-prefixed tag also publishes that tested
package to Gitbub Releases, provided the tag matches the version inside the package.

To release, bump the version in `CMakeLists.txt` and merge it into `master`.
The workflow only creates new releases, it will not overwrite an existing one.
After CI passes, tag the merged commit and push the tag (example for `1.0.1`):

```sh
git switch master
git pull --ff-only
git tag -a v1.0.1 -m 'Release 1.0.1'
git push origin v1.0.1
```

# Example Usage


```cpp
Kiss::Kar *archive = Kiss::Kar::create();
archive->addFile("hello.txt", "Hello, World!\n");
archive->save("test.kar");
delete archive;
```

# Authors

* Braden McDorman

# License

libkar is released under the terms of the GPLv3 license. For more information, see the LICENSE file in the root of this project.

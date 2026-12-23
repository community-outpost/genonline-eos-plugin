# Generals Online EOS plugin

`genonline_eos`: Easy Anti-Cheat client, EOS P2P transport and EOS Connect linked account.

## Requirements

- `genonline-plugin-sdk`, by default in `../genonline-plugin-sdk`.
- The EOS SDK `Include`, `Lib` and `Bin` in `EOS/`, from the Epic developer portal. 1.18.1 for Windows x86, 1.20.1 for Windows x64, macOS and Linux. EOS SDK 1.20 ships no x86 libraries.
- CMake 3.21+ and MSVC or clang-cl on Windows, Clang and Ninja on macOS, or GCC or Clang on Linux.

## Target

| Platform profile | Plugin | EOS library |
|---|---|---|
| `windows`: Windows x86, the platform the game ships on | `genonline_eos.dll` | `EOSSDK-Win32-Shipping.dll` |
| `windows`: Windows x64, for the 64-bit bgfx client | `genonline_eos.dll` | `EOSSDK-Win64-Shipping.dll` |
| `macos`: macOS arm64 | `genonline_eos.dylib` | `libEOSSDK-Mac-Shipping.dylib` |
| `linux`: Linux x64 | `genonline_eos.so` | `libEOSSDK-Linux-Shipping.so` |

Everything that depends on the platform lives in its profile in `cmake/platform-profiles`: the compiler check, the
compile options, the files of the EOS SDK, the plugin library settings and the adapter of the platform layer in
`src/platform`. The build picks the profile of the system it runs on, or the one in `GENONLINE_PLATFORM`.

## Build

```sh
cmake --preset <preset>
cmake --build --preset <preset>
ctest --preset <preset>
```

| Preset | Compiler |
|---|---|
| `win32-msvc` | MSVC, x86 |
| `win32-clang` | clang-cl, x86 |
| `win64-msvc` | MSVC, x64 |
| `win64-clang` | clang-cl, x64 |
| `macos-arm64` | Clang, arm64 |
| `linux-x64` | the default compiler, x64 |

The clang presets need the Visual Studio component "MSBuild support for LLVM (clang-cl) toolset". Output goes to `build/<preset>/`.

`build/<preset>/plugins/genonline_eos/` then holds the plugin, the EOS library and the unsigned `plugin.manifest`. Sign it as the SDK describes.

| Cache variable | Default |
|---|---|
| `GENONLINE_PLUGIN_SDK_DIR` | `../genonline-plugin-sdk` |
| `GENONLINE_EOS_SDK_DIR` | `EOS` |
| `GENONLINE_EOS_VERSION` | `2026.11.0` |
| `GENONLINE_EOS_PRODUCT_ID`, `_SANDBOX_ID`, `_DEPLOYMENT_ID`, `_CLIENT_ID`, `_CLIENT_SECRET` | empty |

Without credentials `Initialize` returns `GENONLINE_PLUGIN_RESULT_MISSING_CREDENTIALS`.

## EOS Developer Portal setup

In the product's **Product Settings**:

1. **Identity Providers**: add an **OpenID** provider using **JWKS**. Set the JWKS URL of your Generals Online service, the expected audience (`aud`) of its EOS token and the claim that holds the display name. The account id is the token's `sub`.
2. **Sandboxes** > **Identity Providers**: enable that provider in the sandbox the build uses.
3. **Clients**: add a client policy, either the predefined **Peer2Peer** or a custom one with the P2P features and Anti-Cheat `authenticateForLocalUser`, with **User required** on. Then add a client with that policy. Its client id and secret go into the build.
4. **SDK Download & Credentials**: the product, sandbox and deployment ids.

For Easy Anti-Cheat, the organization must sign the Anti-Cheat agreement. Each release then needs an integrity catalog made with the product's integrity keys, and the game is started through the EAC bootstrapper.

See [Identity Provider Management](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/identity-provider-management) and [Client and Client Policy](https://dev.epicgames.com/docs/epic-online-services/eos-fundamentals/client-and-client-policy).

// SPDX-License-Identifier: MIT
// The dlopen adapter of the platform layer.
#include "platform/platform.h"

#include <dlfcn.h>
#include <limits.h>

#include <cstdlib>

namespace genonline_eos
{
namespace platform
{

namespace
{

// An address inside this module, so the lookup finds the library that holds this code.
void ModuleAnchor()
{
}

} // namespace

std::string ThisModulePath()
{
	Dl_info info = {};
	if (dladdr(reinterpret_cast<const void*>(&ModuleAnchor), &info) == 0 || info.dli_fname == nullptr)
	{
		return std::string();
	}
	return std::string(info.dli_fname);
}

bool ThisModuleFolderIsUsable()
{
	const std::string path = ThisModulePath();
	return !path.empty() && path.size() < PATH_MAX;
}

void* OpenLibrary(const std::string& path, std::string* error)
{
	void* library = dlopen(path.c_str(), RTLD_NOW | RTLD_LOCAL);
	if (library == nullptr && error != nullptr)
	{
		const char* reason = dlerror();
		*error = std::string("dlopen failed: ") + (reason != nullptr ? reason : "unknown reason");
	}
	return library;
}

void* FindSymbol(void* library, const char* name)
{
	if (library == nullptr || name == nullptr)
	{
		return nullptr;
	}
	return dlsym(library, name);
}

bool RunsUnderWine()
{
	// A program that loads libraries with dlopen runs natively, never under Wine.
	return false;
}

std::string EnvironmentVariable(const char* name)
{
	const char* value = std::getenv(name);
	return value != nullptr ? std::string(value) : std::string();
}

} // namespace platform
} // namespace genonline_eos

// SPDX-License-Identifier: MIT
// The Null adapter of the platform layer, for a platform whose profile names no adapter: it knows no module path and
// loads no library.
#include "platform/platform.h"

namespace genonline_eos
{
namespace platform
{

std::string ThisModulePath()
{
	return std::string();
}

bool ThisModuleFolderIsUsable()
{
	return false;
}

void* OpenLibrary(const std::string&, std::string* error)
{
	if (error != nullptr)
	{
		*error = "this platform has no adapter that loads libraries";
	}
	return nullptr;
}

void* FindSymbol(void*, const char*)
{
	return nullptr;
}

bool RunsUnderWine()
{
	return false;
}

std::string EnvironmentVariable(const char*)
{
	return std::string();
}

} // namespace platform
} // namespace genonline_eos

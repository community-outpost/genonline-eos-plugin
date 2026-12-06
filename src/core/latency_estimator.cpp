// SPDX-License-Identifier: MIT
#include "core/latency_estimator.h"

#include <cmath>

namespace genonline_eos
{

bool LatencyEstimator::AddSample(double roundTripMs)
{
	if (!(roundTripMs >= 0.0) || roundTripMs > kOutlierMs)
	{
		return false;
	}
	if (!m_hasSample)
	{
		m_smoothed = roundTripMs;
		m_hasSample = true;
	}
	else
	{
		m_smoothed += kSmoothing * (roundTripMs - m_smoothed);
	}
	return true;
}

bool LatencyEstimator::AddProbe(uint64_t sentMs, uint64_t nowMs)
{
	if (sentMs > nowMs)
	{
		return false;
	}
	if (!m_hasReply)
	{
		m_hasReply = true;
		m_firstReplyMs = nowMs;
		return false;
	}
	if (sentMs < m_firstReplyMs)
	{
		return false;
	}
	return AddSample(static_cast<double>(nowMs - sentMs));
}

int32_t LatencyEstimator::Milliseconds() const
{
	if (!m_hasSample)
	{
		return 0;
	}
	const int32_t rounded = static_cast<int32_t>(std::lround(m_smoothed));
	return rounded < 1 ? 1 : rounded;
}

} // namespace genonline_eos

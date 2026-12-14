// SPDX-License-Identifier: GPL-3.0-or-later

// VideoToolbox, as videocodecd asks for it on this phone.
//
// videocodecd is Apple's bridge between the AVFoundation/CoreMedia clients and the hardware
// decoder behind AppleVideoToolboxParavirtualizationUserClient. The phone has no such decoder:
// its H.264 and HEVC decoding is MediaCodec's, on Android's side of the link. What this file
// answers is the part of IOSurface, IOKit and the shared-memory protocol that a session needs
// before it can ask for a frame at all; the frames themselves come from the host over
// kernel/videolink.h, one surface at a time.
//
// A session here is a handle and a queue. No decoder runs in this process: a client's call to
// start a session returns after the host says it took the stream's description, and each call
// that asks for a decoded frame returns after the host writes the frame's pixels into the
// surface the client lent us.
#pragma once
#include <cstdint>
#include <string>
#include <vector>

namespace idroid::videotoolbox {

// Registers the device-tree node that makes AppleAVDUserClient openable, beside AppleSMC.
void publish();

// IOKit user client: index and its arguments, as iokit_user_client_trap passes them.
uint64_t trap(uint32_t index, const uint64_t* p);

// Starts serving the decoder link (--video-port). False if the socket is absent, in which
// case every decode is refused the way a phone without the decoder refuses it.
bool start_link(int port);
void stop_link();

// The format descriptions a session was started with, for the host's MediaCodec setup.
struct Format {
  uint32_t codec;       // 'avc1' H.264, 'hvc1' HEVC
  uint32_t width, height;
  uint32_t bit_depth;   // 8 or 10
  std::vector<uint8_t> extradata;  // avcC / hvcC
};

}  // namespace idroid::videotoolbox

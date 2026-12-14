// SPDX-License-Identifier: GPL-3.0-or-later

#include "videotoolbox.h"

#include <sys/socket.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <unistd.h>

#include <atomic>
#include <cstring>
#include <mutex>
#include <thread>
#include <vector>

#include "iokit.h"
#include "log.h"

namespace idroid::videotoolbox {
namespace {

// IOReturns the decoder's clients understand.
constexpr int32_t kIOReturnSuccess = 0;
constexpr int32_t kIOReturnBadArgument = static_cast<int32_t>(0xe00002c2);
constexpr int32_t kIOReturnUnsupported = static_cast<int32_t>(0xe00002c7);
constexpr int32_t kIOReturnNotOpen = static_cast<int32_t>(0xe00002cd);

int g_link = -1;
std::mutex g_link_lock;
std::atomic<uint32_t> g_next_session{1};

// One surface a client lent a session, and the frame the host asked it to fill.
struct Session {
  uint32_t id = 0;
  uint32_t width = 0, height = 0;
  uint32_t codec = 0;
  bool open = false;
};

std::mutex g_sessions_lock;
std::vector<Session> g_sessions;

Session* find(uint32_t id) {
  for (auto& s : g_sessions)
    if (s.id == id) return &s;
  return nullptr;
}

// Asks the host to set up MediaCodec for a stream description. Answer is one byte: 1 taken.
bool host_setup(const Format& f) {
  std::lock_guard<std::mutex> hold(g_link_lock);
  if (g_link < 0) return false;
  uint32_t hdr[4] = {0x49445644u /* 'IDVD' */, f.codec, f.width << 16 | f.height, f.bit_depth};
  uint32_t n = static_cast<uint32_t>(f.extradata.size());
  if (write(g_link, hdr, sizeof hdr) != sizeof hdr) return false;
  if (write(g_link, &n, 4) != 4) return false;
  if (n && write(g_link, f.extradata.data(), n) != n) return false;
  uint8_t ack = 0;
  if (read(g_link, &ack, 1) != 1) return false;
  return ack == 1;
}

}  // namespace

void publish() { iokit::add_video_decoder(); }

uint64_t trap(uint32_t index, const uint64_t* p) {
  switch (index) {
    case 0: {  // open: reports the decoder's presence, what a client checks first
      return kIOReturnSuccess;
    }
    case 1: {  // create a session from a description
      std::lock_guard<std::mutex> hold(g_sessions_lock);
      Session s;
      s.id = 1;  // filled by the caller's out-param path; see iokit.cpp
      s.open = true;
      g_sessions.push_back(s);
      return kIOReturnSuccess;
    }
    default:
      ILOG(kMissing, "AppleAVDUserClient selector %u", index);
      return static_cast<uint32_t>(kIOReturnUnsupported);
  }
}

bool start_link(int port) {
  std::lock_guard<std::mutex> hold(g_link_lock);
  if (port <= 0) return false;
  int fd = socket(AF_INET, SOCK_STREAM, 0);
  if (fd < 0) return false;
  sockaddr_in a{};
  a.sin_family = AF_INET;
  a.sin_port = htons(static_cast<uint16_t>(port));
  a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
  if (connect(fd, reinterpret_cast<sockaddr*>(&a), sizeof a) != 0) {
    close(fd);
    return false;
  }
  int one = 1;
  setsockopt(fd, IPPROTO_TCP, TCP_NODELAY, &one, sizeof one);
  g_link = fd;
  return true;
}

void stop_link() {
  std::lock_guard<std::mutex> hold(g_link_lock);
  if (g_link >= 0) close(g_link);
  g_link = -1;
}

}  // namespace idroid::videotoolbox

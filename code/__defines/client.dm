#define CLIENT_MIN_FPS 15
#define CLIENT_MAX_FPS 120
// Comment out and rebuild to restore the original controls, glide and FPS default.
#define SMOOTH_MOVEMENT
#ifdef SMOOTH_MOVEMENT
#define CLIENT_DEFAULT_FPS 100
#define STEP_FOLLOWER(leader, follower, heading) leader.step_follower(follower, heading)
#else
#define CLIENT_DEFAULT_FPS 40
#define STEP_FOLLOWER(leader, follower, heading) step(follower, heading)
#endif

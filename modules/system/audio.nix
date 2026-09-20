# Native PipeWire audio.
{ ... }:

{
  # Realtime scheduling, handed out over D-Bus with a watchdog so a runaway
  # thread cannot wedge the machine.
  security.rtkit.enable = true;

  services.pipewire = {
    # The graph itself: devices and applications as nodes, and the links between
    # them.
    enable = true;

    # Redirects programs that open ALSA directly into the graph. Without it one
    # of them takes the card exclusively and locks out the rest.
    #
    # There is no 32-bit half. That is a second build of PipeWire for i686 and
    # half a gigabyte of closure, for Steam and Wine -- neither of which is
    # installed.
    alsa.enable = true;

    # A PulseAudio-protocol server, for applications that speak no other.
    pulse.enable = true;

    # The policy half. PipeWire can link two nodes but has no opinion about
    # which, so without a session manager the graph stays silent. It also
    # supplies wpctl, which the volume bindings in mango/config.conf call.
    wireplumber.enable = true;
  };
}

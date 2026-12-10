from __future__ import annotations

import logging
import signal
import threading

from gi.repository import GLib

log = logging.getLogger(__name__)


def run_in_thread(work, done=None) -> None:
    """Runs ``work()`` on a worker thread, then ``done(result, error)`` on the main loop."""

    def runner():
        try:
            result, error = work(), None
        except Exception as exc:  # reported to the caller
            result, error = None, exc
            log.debug("worker error", exc_info=True)
        if done is not None:
            GLib.idle_add(lambda: (done(result, error), False)[1])

    threading.Thread(target=runner, daemon=True).start()


QUIT_SIGNALS = (signal.SIGINT, signal.SIGTERM, signal.SIGHUP)


def quit_on_signals(quit_app) -> None:
    """Ctrl+C in the terminal, ``kill`` or the terminal closing quit the program cleanly,
    like Quit with "Leave Open" (remote-viewer windows stay). Python's own SIGINT handler
    never runs inside a GLib/Qt main loop that has no Python code to execute, so the
    signals are taken by the main loop itself (Qt on Linux runs on GLib's loop too)."""

    def handler(signum):
        log.info("signal %s: quitting", signum)
        quit_app()
        return GLib.SOURCE_CONTINUE

    for signum in QUIT_SIGNALS:
        GLib.unix_signal_add(GLib.PRIORITY_HIGH, signum, handler, signum)


def error_text(error: BaseException) -> str:
    text = str(error)
    return text or error.__class__.__name__

{"tool_use":"Bash","command":"bash <scratchpad>/e2e.sh"}
=== rerun src (web must restart after src completes)
web before: 2026-11-18T18:26:57.891641003Z
success: True None
web after:  2026-11-18T18:43:20.140888Z
=== rerun web (regular service -> refused)
success: False Service 'web' of project 'lh-oneshot-test' is not a one-shot service
Memory note written: "Making DockerCommandExecutorService.ExecuteComposeCommandAsync virtual breaks SelfUpdateServiceTests (timing-dependent test)"; "Workaround: test compose argument building through a pure helper instead (as OneShotDetector.GetRerunTargets)"
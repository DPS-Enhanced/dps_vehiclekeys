-- DPS Enhanced: this is our own build, so it does not ask the original's repository whether a
-- newer version is out. It still needs a qbx_core new enough for what it calls.
assert(lib.checkDependency('qbx_core', '1.20.0'), 'qbx_core v1.20.0 or higher is required')

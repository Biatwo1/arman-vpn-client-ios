//go:build ios

package mobile

import "runtime/debug"

// In the iPhone's tunnel extension the core runs under a memory limit (the
// system ends the extension past it), and Go's runtime keeps the heap at
// twice its live size by default. A smaller heap costs a little more
// collection and keeps the extension within its limit.
func init() { debug.SetGCPercent(40) }

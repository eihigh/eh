// Package eh provides error-handling utilities.
package eh

import "fmt"

// checkpoint represents the fallback point.
type checkpoint struct {
	sp    uintptr
	bp    uintptr
	ctxt  uintptr
	pc    uintptr
	probe uintptr // BP of Handle's parent

	err error
}

type Check func(error)

func waserror(cp *checkpoint) bool
func raise(cp *checkpoint) bool
func getbp(skip int) uintptr

func Handle() (check Check, err error) {
	var cp checkpoint
	if waserror(&cp) {
		return nil, cp.err
	}
	return cp.raise, nil
}

//go:noinline
func (cp *checkpoint) raise(err error) {
	if err == nil {
		return
	}
	cp.err = err

	bp := getbp(1)
	d := bp - cp.probe
	cp.probe += d
	cp.sp += d
	cp.bp += d
	cp.ctxt += d
	raise(cp)
	panic("unreachable")
}

func Wrapf(err error, format string, args ...any) error {
	if err == nil {
		return nil
	}
	return fmt.Errorf(format+": %w", append(args, err)...)
}

package eh_test

import (
	"errors"
	"fmt"

	"github.com/eihigh/eh"
)

func Example() {
	check, err := eh.Handle()
	if err != nil {
		fmt.Println("error:", err)
		return
	}
	v, err := read()
	check(err)
	fmt.Println("value:", v)

	// Output:
	// error: unsupported operation
}

func read() (string, error) {
	return "", errors.ErrUnsupported
}

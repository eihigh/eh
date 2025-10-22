NOTICE: Unfortunately this package does not work

---

# eh
Eh? Error Handling?

This package is based on the [github.com/lufia/try](github.com/lufia/try) package but some APIs are changed.

[![GoDev][godev-image]][godev-url]
[![Actions Status][actions-image]][actions-url]

## Supported Architectures

* amd64
* arm64

## Usage

This is a simple example.

```go
import (
	"net/url"
	"os"

	"github.com/eihigh/eh"
)

func Run(file string) (string, error) {
	check, err := eh.Handle()
	if err != nil {
		return "", err
	}
	s, err := os.ReadFile(file)
	check(err)
	u, err := url.Parse(string(s))
	check(err)
	return u.Path, nil
}

```

*eh.Handle* creates a "checkpoint" and returns a *check* function that rewinds to the checkpoint when an error is passed to it, then return nil error at the first time.

After that, above code calls *os.ReadFile* and *url.Parse* functions, passing their error values to *check* function. If either these functions returns an error, *check* rewind the program to the checkpoint, then *eh.Handle* will return the error.

**I strongly recommend that check and Handle should call on the same stack.**

## Example

Error handling in Go sometimes gets flustrated. For instance:

```go
func GetAlerts(w http.ResponseWriter, r *http.Request) {
	if err := r.ParseForm(); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	orgID, err := strconv.Atoi(r.Form.Get("orgId"))
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	alerts, err := repository.FetchAlerts(orgID)
	if err != nil {
		http.Error(w, err.Error(), http.InternalServerError)
		return
	}
	body, err := json.Marshal(alerts)
	if err != nil {
		http.Error(w, err.Error(), http.InternalServerError)
		return
	}
	...
}
```

The example above can rewrite more simple with **eh**.

```go
func GetAlerts(w http.ResponseWriter, r *http.Request) {
	check400, err := eh.Handle()
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	check500, err := eh.Handle()
	if err != nil {
		http.Error(w, err.Error(), http.InternalServerError)
		return
	}

	check400(r.ParseForm())
	orgID, err := strconv.Atoi(r.Form.Get("orgId"))
	check400(err)
	alerts, err := repository.FetchAlerts(orgID)
	check500(err)
	body, err := json.Marshal(alerts)
	check500(err)
	...
}
```

[godev-image]: https://pkg.go.dev/badge/github.com/eihigh/eh
[godev-url]: https://pkg.go.dev/github.com/eihigh/eh
[actions-image]: https://github.com/eihigh/eh/actions/workflows/test.yml/badge.svg
[actions-url]: https://github.com/eihigh/eh/actions/workflows/test.yml
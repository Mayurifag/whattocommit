package main

import (
	"bytes"
	"log"
	"math/rand/v2"
	"os"

	"github.com/valyala/fasthttp"
)

func main() {
	data, err := os.ReadFile("commit_messages.txt")
	if err != nil {
		log.Fatal(err)
	}
	var messages [][]byte
	for line := range bytes.SplitSeq(data, []byte("\n")) {
		line = bytes.TrimSuffix(line, []byte("\r"))
		if len(line) > 0 {
			messages = append(messages, line)
		}
	}
	if len(messages) == 0 {
		log.Fatal("commit_messages.txt contains no messages")
	}
	all := bytes.Join(messages, []byte("\n"))

	err = fasthttp.ListenAndServe(":8080", func(ctx *fasthttp.RequestCtx) {
		ctx.SetContentType("text/plain")
		switch string(ctx.Path()) {
		case "/":
			ctx.Response.SetBodyRaw(messages[rand.IntN(len(messages))])
		case "/all":
			ctx.Response.SetBodyRaw(all)
		default:
			ctx.NotFound()
		}
	})
	if err != nil {
		log.Fatal(err)
	}
}

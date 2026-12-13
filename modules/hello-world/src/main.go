package main

import (
	"fmt"
	"log"
	"net/http"
	"os"

	_ "embed"
)

// placeholderToken is the nonsense value in config/ci.config.toml (used for CI builds).
const placeholderToken = "INVALID_PLACEHOLDER_DO_NOT_USE"

type Server struct {
	IsProd bool
}

// rejectPlaceholder returns 500 in prod when the placeholder config is loaded.
func (s *Server) rejectPlaceholder(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if s.IsProd {
			http.Error(w, "Server misconfigured: placeholder config in use", http.StatusInternalServerError)
			return
		}
		next(w, r)
	}
}

// The handler function handles incoming HTTP requests.
func (s *Server) helloHandler(w http.ResponseWriter, r *http.Request) {
	// Send a simple text response back to the client
	fmt.Fprint(w, "Hello, World! You have reached the Go server (v6).")
}

func healthzHandler(w http.ResponseWriter, r *http.Request) {
	// Send a simple health check response back to the client
	fmt.Fprint(w, "OK")
}

func readyzHandler(w http.ResponseWriter, r *http.Request) {
	// Send a simple readiness check response back to the client
	fmt.Fprint(w, "OK")
}

func main() {
	env := os.Getenv("ENV")

	// Create a new request multiplexer (router)
	mux := http.NewServeMux()

	// Register the handler function for the root path "/"
	server := &Server{IsProd: env == "PROD"}
	mux.HandleFunc("/", server.helloHandler)
	mux.HandleFunc("/healthz", healthzHandler)
	mux.HandleFunc("/readyz", readyzHandler)

	// Define the port to listen on
	port := ":8080"
	fmt.Printf("Server is starting and listening on port %s...\n", port)

	// Start the server and log any fatal errors if it fails to start
	if err := http.ListenAndServe(port, mux); err != nil {
		log.Fatalf("Server failed to start: %v", err)
	}
}

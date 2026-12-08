FROM golang:1.27@sha256:d5a38a76c1e316c313b425959e05794b58b1c801efd690a5c423f830e7a3e964

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY *.go ./

# Build
RUN CGO_ENABLED=0 GOOS=linux go build -o /rolldice

EXPOSE 8081

# Run
CMD ["/rolldice"]

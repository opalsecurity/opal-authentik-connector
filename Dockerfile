FROM golang:1.27 AS build
WORKDIR /go/src
COPY go.mod go.sum ./
RUN go mod download
COPY go ./go
COPY main.go .
ENV CGO_ENABLED=0
RUN go build -trimpath -o openapi .

# Ships only the static binary: no shell, package manager or Go toolchain.
FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /go/src/openapi /openapi
ENV GIN_MODE=release
EXPOSE 8080/tcp
ENTRYPOINT ["/openapi"]

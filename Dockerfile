
# Build stage
FROM golang:1.27-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN go build -o main main.go

# Install migrate CLI
RUN apk add --no-cache curl tar
RUN curl -fL https://github.com/golang-migrate/migrate/releases/download/v4.20.1/migrate.linux-amd64.tar.gz | tar xvz

# Runtime stage
FROM alpine:3.22

WORKDIR /app

COPY --from=builder /app/main .
COPY --from=builder /app/migrate /usr/local/bin/migrate

COPY db/migrate ./db/migrate
COPY start.sh .
COPY app.env .

RUN sed -i 's/\r$//' start.sh && chmod +x start.sh

EXPOSE 8080

ENTRYPOINT ["/bin/sh", "/app/start.sh"]
CMD ["/app/main"]
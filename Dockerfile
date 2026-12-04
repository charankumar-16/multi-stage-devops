###################################################################
###################################################################
#Stage 1: getting the src code binary and installing the requirements 
####################################################################
FROM golang:1.22 AS build

WORKDIR /app

COPY go.mod ./

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 go build -o /app/server .

#######################################################################
#stage 2: getting that binary file and running that application
#####################################################################

#Since Go application doesn't need any runtime environment. we can import the distroless image

FROM gcr.io/distroless/static 

WORKDIR /app

COPY --from=build /app/server /app/

EXPOSE 8080

CMD ["./server"]



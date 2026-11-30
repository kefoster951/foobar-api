FROM gcr.io/distroless/static-debian12:nonroot

# Copy the binary from the builder stage
COPY ./whoami /whoami

# Document the port (optional)
EXPOSE 80

# Run the binary
ENTRYPOINT ["/whoami"]


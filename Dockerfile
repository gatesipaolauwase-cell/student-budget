FROM gcc:14.2 AS build
WORKDIR /app
COPY budget.c .
RUN gcc -static -o budget budget.c

FROM scratch
ARG VERSION=1.0
LABEL version=$VERSION
COPY --from=build /app/budget /budget
USER 65534:65534
ENTRYPOINT ["/budget"]
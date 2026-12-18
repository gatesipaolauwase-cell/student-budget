FROM gcc:14.2 AS build
WORKDIR /app
COPY budget.c .
RUN gcc -static -o budget budget.c

FROM scratch
COPY --from=build /app/budget /budget
USER 65534:65534
ENTRYPOINT ["/budget"]
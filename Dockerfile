FROM debian:13
WORKDIR /project
COPY scripts/setup.sh scripts/install.R scripts/
RUN sh scripts/setup.sh
COPY . .
CMD ["make", "analysis"]

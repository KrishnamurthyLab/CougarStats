FROM rocker/shiny:latest

# system libraries of general use
## install debian packages
RUN apt-get update && \
    apt-get install -y \
            sudo \
            libcurl4-gnutls-dev \
            libcairo2-dev \
            libxt-dev \
            libssl-dev \
            libtcl8.6 \
            libtk8.6   \
            libfftw3-dev \
            libnode-dev \
            nodejs \
            libwebp-dev \
            curl

## Install R packages (the build fails if any of them cannot be loaded)
RUN R -e " \
pkgs <- c( \
    'aplpack', 'broom', 'broom.helpers', 'BSDA', 'bslib', 'car', \
    'caret', 'class', 'colourpicker', 'conflicted', 'datamods', \
    'DescTools', 'dplyr', 'DT', 'e1071', 'factoextra', 'forecast', \
    'generics', 'GGally', 'ggfortify', 'ggplot2', 'ggpubr', 'ggsci', \
    'gridExtra', 'haven', 'htmltools', 'iml', 'katex', 'knitr', \
    'latex2exp', 'lmtest', 'magrittr', 'markdown', 'MASS', 'moments', \
    'nortest', 'plotly', 'psych', 'randomForest', 'reactable', \
    'readr', 'readxl', 'reshape2', 'remotes', 'ResourceSelection', \
    'rpart', 'rpart.plot', 'rstatix', 'shapviz', 'shiny', \
    'shinyalert', 'shinyjs', 'shinyMatrix', 'shinythemes', \
    'shinyvalidate', 'shinyWidgets', 'skedastic', 'sortable', \
    'stringr', 'sur', 'thematic', 'tibble', 'tidyr', 'tinytex', \
    'tippy', 'treeshap', 'waiter', 'writexl', 'xgboost', 'xml2', \
    'xtable'); \
install.packages(pkgs, dependencies = TRUE); \
remotes::install_github('deepanshu88/shinyDarkmode@9ae7caf815ad3f5be6010895e1644920e031270f', upgrade = 'never'); \
remotes::install_github('goodekat/ggResidpanel@ac92cc485def196324817e32d17d814def93b7ad', upgrade = 'never'); \
remotes::install_github('rsquaredacademy/olsrr@882937d0369f84a4f3098cbe1b00c727808f4e22', upgrade = 'never'); \
all_pkgs <- c(pkgs, 'shinyDarkmode', 'ggResidpanel', 'olsrr'); \
ok <- vapply(all_pkgs, requireNamespace, logical(1), quietly = TRUE); \
if (!all(ok)) stop('Not installed: ', toString(all_pkgs[!ok]))"

# copy our application into the server, where 'R' is the local path to the app
# Usage: docker build --build-arg APPLICATION_DIRECTORY=<the directory of the
# cougarstats git repo> . "." in the command only indicates that the Dockerfile
# is in the current directory. If you are one directory level above the git
# repository you may write: Usage: docker build --build-arg
# APPLICATION_DIRECTORY=cougarstats -f cougarstats/Dockerfile

ARG APPLICATION_DIRECTORY=.
COPY $APPLICATION_DIRECTORY /srv/shiny-server

## Grant access to server directory
RUN sudo chown -R shiny:shiny /srv/shiny-server

EXPOSE 3838

# Marks the container unhealthy when the app stops answering page requests
# (the page is cached after the first request, so the check is cheap).
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=3 \
    CMD curl -fsS -o /dev/null http://localhost:3838/ || exit 1

LABEL org.opencontainers.image.source=https://github.com/krishnamurthylab/cougarstats
LABEL org.opencontainers.image.description="The latest, containerized version of CougarStats."

CMD ["R", "-e", "shiny::runApp('/srv/shiny-server', host='0.0.0.0', port=3838)"]

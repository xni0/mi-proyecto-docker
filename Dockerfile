# Usamos la imagen oficial
FROM httpd:2.4

# Limpieza y copia de la web
RUN rm -rf /usr/local/apache2/htdocs/*
COPY public_html/ /usr/local/apache2/htdocs/

# Copiamos los archivos de configuración
COPY conf/httpd-vhosts.conf /usr/local/apache2/conf/extra/httpd-vhosts.conf
COPY conf/certs /usr/local/apache2/conf/certs
COPY conf/.htpasswd /usr/local/apache2/conf/.htpasswd

# ACTIVACIÓN DE MÓDULOS (Añadimos mod_status a la lista)
RUN sed -i \
    -e 's/^#\(LoadModule .*mod_ssl.so\)/\1/' \
    -e 's/^#\(LoadModule .*mod_socache_shmcb.so\)/\1/' \
    -e 's/^#\(LoadModule .*mod_rewrite.so\)/\1/' \
    -e 's/^#\(LoadModule .*mod_status.so\)/\1/' \
    -e 's/^#\(Include .*httpd-vhosts.conf\)/\1/' \
    /usr/local/apache2/conf/httpd.conf

# INYECCIÓN DE CONFIGURACIÓN FINAL (Puertos, SSL y Status)
RUN echo "" >> /usr/local/apache2/conf/httpd.conf \
    && echo "# --- CONFIGURACION EXTRA ---" >> /usr/local/apache2/conf/httpd.conf \
    && echo "Listen 443" >> /usr/local/apache2/conf/httpd.conf \
    && echo "SSLSessionCache shmcb:/usr/local/apache2/logs/ssl_scache(512000)" >> /usr/local/apache2/conf/httpd.conf \
    && echo "SSLSessionCacheTimeout 300" >> /usr/local/apache2/conf/httpd.conf \
    && echo "" >> /usr/local/apache2/conf/httpd.conf \
    && echo "# TAREA 6: Server Status" >> /usr/local/apache2/conf/httpd.conf \
    && echo "<Location /server-status>" >> /usr/local/apache2/conf/httpd.conf \
    && echo "    SetHandler server-status" >> /usr/local/apache2/conf/httpd.conf \
    && echo "    Require all granted" >> /usr/local/apache2/conf/httpd.conf \
    && echo "</Location>" >> /usr/local/apache2/conf/httpd.conf

# Puertos
EXPOSE 80 443
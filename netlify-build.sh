#!/usr/bin/env bash
# Roda no Netlify a cada publicação. Cria o arquivo frontend/_redirects, que manda
# para o servidor do Render tudo o que não for um arquivo da pasta frontend.
set -e

if [ -z "$BACKEND_URL" ]; then
    echo "ERRO: defina a variável BACKEND_URL no Netlify (Site configuration → Environment variables)."
    echo "Exemplo: https://studymind.onrender.com"
    exit 1
fi

# Tira a barra do final, se tiver
URL="${BACKEND_URL%/}"

# "200" = o Netlify busca a resposta no Render e entrega como se fosse dele
# (o endereço no navegador continua sendo o do Netlify, e o login funciona)
printf '/*  %s/:splat  200\n' "$URL" > frontend/_redirects

echo "Redirecionamento criado para: $URL"

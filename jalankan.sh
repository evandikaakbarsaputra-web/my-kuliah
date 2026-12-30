# Pemakaian: source jalankan.sh
jalankan() {
  docker rm -f so-ollama >/dev/null 2>&1
  docker run -d --name so-ollama -p 127.0.0.1:11434:11434 \
    -v so-ollama:/root/.ollama "$@" ollama/ollama:0.40.22 >/dev/null
  sleep 3
}

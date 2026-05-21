# Publicação no Docker Hub

Este guia explica como publicar a imagem Docker do projeto no Docker Hub.

## Pré-requisitos

1. **Conta Docker Hub**
   - Crie uma conta em: https://hub.docker.com/
   - Confirme seu email

2. **Docker CLI instalado**
   ```bash
   docker --version
   ```

3. **Autenticação no Docker**
   ```bash
   docker login
   ```
   - Digite seu username do Docker Hub
   - Digite seu token ou senha

## Processo de Publicação

### Passo 1: Build da Imagem

```bash
# Navegar até o diretório do projeto
cd financial-helth-calculator

# Build com tags apropriadas
docker build -t seu-username/financial-health-calculator:latest .
docker build -t seu-username/financial-health-calculator:1.0.0 .
```

**Nota**: Substitua `seu-username` pelo seu username no Docker Hub

### Passo 2: Validar Imagem

```bash
# Listar imagens
docker images | grep financial-health-calculator

# Testar imagem localmente
docker run -p 8000:8000 seu-username/financial-health-calculator:latest

# Verificar se está rodando
curl http://localhost:8000/docs
```

### Passo 3: Push para Docker Hub

```bash
# Push da latest
docker push seu-username/financial-health-calculator:latest

# Push da versão específica
docker push seu-username/financial-health-calculator:1.0.0

# Ou push de ambas
docker push seu-username/financial-health-calculator
```

### Passo 4: Verificar no Docker Hub

1. Acesse: https://hub.docker.com/r/seu-username/financial-health-calculator
2. Verifique se as tags aparecem corretamente
3. Copie o link: `seu-username/financial-health-calculator`

## Exemplo Prático

```bash
# 1. Fazer login
docker login
# Username: fabioagc
# Password: <seu-token>

# 2. Build
docker build -t fabioagc/financial-health-calculator:1.0.0 .
docker build -t fabioagc/financial-health-calculator:latest .

# 3. Verificar build
docker images | grep financial-health-calculator

# 4. Push
docker push fabioagc/financial-health-calculator:1.0.0
docker push fabioagc/financial-health-calculator:latest

# 5. Resultado esperado
# The push refers to repository [docker.io/fabioagc/financial-health-calculator]
# 1.0.0: digest: sha256:abc123...
# latest: digest: sha256:abc123...
```

## Entrega no GitHub

Após publicar no Docker Hub, atualize o README do projeto:

```markdown
## Docker Hub Image

A imagem Docker está disponível no Docker Hub:

```bash
docker pull fabioagc/financial-health-calculator
```

**Link**: https://hub.docker.com/r/fabioagc/financial-health-calculator

### Executar com Docker:

```bash
docker run -p 8000:8000 fabioagc/financial-health-calculator:latest
```

### Usar no Docker Compose:

```yaml
services:
  app:
    image: fabioagc/financial-health-calculator:latest
    ports:
      - "8000:8000"
```
```

## Automação no Jenkins

Para automatizar o push no Jenkins, adicione ao Jenkinsfile:

```groovy
stage('Push to Docker Hub') {
    steps {
        script {
            withCredentials([usernamePassword(credentialsId: 'docker-hub-credentials', 
                                            usernameVariable: 'DOCKER_USER', 
                                            passwordVariable: 'DOCKER_PASSWORD')]) {
                sh '''
                    echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USER" --password-stdin
                    docker push fabioagc/financial-health-calculator:${BUILD_NUMBER}
                    docker push fabioagc/financial-health-calculator:latest
                    docker logout
                '''
            }
        }
    }
}
```

## Troubleshooting

### Erro: "denied: requested access to the resource is denied"

```bash
# Causa: Tag com nome errado
# Solução: Use seu username do Docker Hub

docker tag financial-health-calculator:latest seu-username/financial-health-calculator:latest
docker push seu-username/financial-health-calculator:latest
```

### Erro: "repository does not exist or may require 'docker login'"

```bash
# Causa: Não autenticado
# Solução:
docker login
docker push seu-username/financial-health-calculator:latest
```

### Erro: "manifest unknown"

```bash
# Causa: Tag não existe
# Solução: Verificar tags
docker images seu-username/financial-health-calculator
docker build -t seu-username/financial-health-calculator:latest .
```

## Boas Práticas

1. **Usar tags semânticas**
   ```bash
   docker build -t seu-username/financial-health-calculator:1.0.0 .
   docker build -t seu-username/financial-health-calculator:1.0 .
   docker build -t seu-username/financial-health-calculator:latest .
   ```

2. **Documentar no README**
   - Incluir instruções de uso
   - Listar variáveis de ambiente
   - Mostrar exemplo com docker-compose

3. **Usar .dockerignore**
   ```
   .git
   .gitignore
   node_modules
   __pycache__
   venv
   .env
   ```

4. **Manter imagem pequena**
   - Use alpine quando possível
   - Multi-stage builds
   - Remover arquivos temporários

5. **Tag de versão também como latest**
   ```bash
   docker push seu-username/financial-health-calculator:1.0.0
   docker tag seu-username/financial-health-calculator:1.0.0 seu-username/financial-health-calculator:latest
   docker push seu-username/financial-health-calculator:latest
   ```

## Próximas Etapas

Após publicar no Docker Hub:

1. ✅ Atualizar README com link da imagem
2. ✅ Testar pull da imagem em outra máquina
3. ✅ Configurar Jenkins para push automático
4. ✅ Adicionar badges no README
5. ✅ Documentar uso em docker-compose

## Referências

- [Docker Hub Documentation](https://docs.docker.com/docker-hub/)
- [Docker Push Documentation](https://docs.docker.com/engine/reference/commandline/push/)
- [Best Practices for Writing Dockerfiles](https://docs.docker.com/develop/dev-best-practices/)


# Docker e Jenkins Pipeline Setup

Este documento descreve a configuração e uso do Dockerfile, Jenkinsfile e Docker Compose para o projeto Finance Health Calculator.

## Sumário

- [3.1 Dockerfile e Pipeline Jenkins](#31-dockerfile-e-pipeline-jenkins)
- [3.2 Docker Hub](#32-docker-hub)
- [3.3 Docker Compose](#33-docker-compose)

---

## 3.1 Dockerfile e Pipeline Jenkins

### Dockerfile

O arquivo `Dockerfile` utiliza um build multi-stage para otimizar a imagem final:

1. **Frontend Builder Stage**: Compila o React/TypeScript
2. **Main Application Stage**: Setup do Python, instalação de dependências e execução da aplicação

#### Características:
- Python 3.11 slim como base
- Node.js e npm instalados para possíveis necessidades de runtime
- Pytest e pytest-plugins para testes
- Health checks configurados
- Portas expostas: 8000 (backend)

#### Build Manual:
```bash
# Build da imagem
docker build -t financial-health-calculator:latest .

# Com tag específica
docker build -t financial-health-calculator:v1.0 .

# Executar container
docker run -p 8000:8000 financial-health-calculator:latest
```

### Jenkinsfile

O pipeline Jenkins é totalmente declarativo (não usa interface gráfica) com as seguintes etapas obrigatórias:

#### Etapas do Pipeline:

1. **Checkout**: Clone do repositório
2. **Setup**: Criação de diretórios e informações de ambiente
3. **Install Dependencies**: Instalação de dependências Python e Node
4. **Test Backend**: Execução de testes com pytest e geração de cobertura
5. **Test Frontend**: Build do React/Vite
6. **Build Application**: Build da imagem Docker e criação de package
7. **Archive Artifacts**: Armazenamento de artefatos
8. **Send Notification**: Envio de email com resultado da execução

#### Artefatos Gerados:
- `junit-backend.xml`: Relatório de testes JUnit
- `coverage.xml`: Relatório de cobertura em formato XML
- `coverage-report/index.html`: Relatório HTML de cobertura
- `application-${BUILD_NUMBER}.tar.gz`: Package compactado da aplicação
- Docker image taggeada com número da build

#### Variáveis de Ambiente Necessárias (Jenkins Credentials):

```
recipient-email          # Email para notificações
sender-email            # Email do remetente
sender-password         # Senha do email (se necessário)
docker-registry-credentials  # Credentials do Docker Hub
```

#### Configuração no Jenkins:

1. Criar nova Pipeline Job
2. Apontar para este repositório
3. Configurar path: `Jenkinsfile`
4. Adicionar credentials necessárias em `Manage Jenkins > Credentials`
5. Executar build

### Script send_email.py

Script Python que envia notificações de email sobre a execução do pipeline.

#### Variáveis de Ambiente:

```bash
# Obrigatórias:
export RECIPIENT_EMAIL="seu-email@example.com"

# Opcionais:
export JENKINS_BUILD_STATUS="SUCCESS"        # SUCCESS, FAILURE, UNSTABLE
export JENKINS_BUILD_NUMBER="123"
export JENKINS_BUILD_URL="http://jenkins.url/job/xxx/123"
export JENKINS_JOB_NAME="Job Name"
export SMTP_SERVER="smtp.gmail.com"          # Default: smtp.gmail.com
export SMTP_PORT="587"                       # Default: 587
export SENDER_EMAIL="noreply@example.com"
export SENDER_PASSWORD="app-password"        # Deixar vazio para teste
```

#### Uso Manual:

```bash
# Com variáveis de ambiente
export RECIPIENT_EMAIL="seu-email@example.com"
export JENKINS_BUILD_STATUS="SUCCESS"
python send_email.py

# Teste com MailHog (sem autenticação)
export RECIPIENT_EMAIL="test@local"
export SMTP_SERVER="localhost"
python send_email.py
```

---

## 3.2 Docker Hub

### Criar e Publicar Imagem

#### Pré-requisitos:
- Conta no Docker Hub: https://hub.docker.com/
- Docker CLI instalado e autenticado

#### Passos:

1. **Login no Docker Hub:**
```bash
docker login -u seu-usuario
# Digite sua senha
```

2. **Build da imagem com tag correta:**
```bash
docker build -t seu-usuario/financial-health-calculator:latest .
docker build -t seu-usuario/financial-health-calculator:1.0.0 .
```

3. **Push para Docker Hub:**
```bash
docker push seu-usuario/financial-health-calculator:latest
docker push seu-usuario/financial-health-calculator:1.0.0
```

4. **Verificar no Docker Hub:**
   - Acesse: https://hub.docker.com/r/seu-usuario/financial-health-calculator
   - Compartilhe este link no repositório GitHub

#### Jenkins Automation:

O Jenkinsfile pode ser configurado para fazer push automático. Adicione ao stage "Build Application":

```groovy
stage('Push to Docker Hub') {
    steps {
        script {
            sh '''
                docker login -u ${DOCKER_REGISTRY_USR} -p ${DOCKER_REGISTRY_PSW}
                docker push ${DOCKER_HUB_REPO}:${BUILD_NUMBER}
                docker push ${DOCKER_HUB_REPO}:latest
                docker logout
            '''
        }
    }
}
```

---

## 3.3 Docker Compose com 4+ Containers

### Visão Geral

O `docker-compose.yml` contém 5 containers que trabalham em conjunto:

| Container | Imagem | Porta | Função |
|-----------|--------|-------|--------|
| postgres | postgres:15-alpine | 5432 | Banco de dados PostgreSQL |
| redis | redis:7-alpine | 6379 | Cache e sessões |
| mailhog | mailhog/mailhog:latest | 1025/8025 | Email testing |
| backend | Local Dockerfile | 8000 | API FastAPI |
| nginx | nginx:alpine | 80/443 | Frontend + Reverse Proxy |

### Comunicação Entre Containers

- **backend ↔ postgres**: Conexão via `postgresql://postgres:5432`
- **backend ↔ redis**: Conexão via `redis://redis:6379`
- **backend ↔ mailhog**: SMTP via `mailhog:1025`
- **nginx ↔ backend**: Reverse proxy via `http://backend:8000`

### Volumes

```yaml
postgres_data       # Persistência de dados PostgreSQL
redis_data         # Persistência de dados Redis
backend_logs       # Logs da aplicação
nginx_logs         # Logs do Nginx
artifacts          # Artefatos do pipeline
reports            # Relatórios de testes
```

### Uso

#### 1. Preparar o Ambiente:

```bash
# Copiar arquivo de configuração
cp .env.example .env

# Editar .env com seus valores (opcional)
nano .env
```

#### 2. Iniciar os Containers:

```bash
# Iniciar em background
docker-compose up -d

# Iniciar com logs visíveis
docker-compose up

# Iniciar apenas alguns serviços
docker-compose up -d postgres redis
```

#### 3. Verificar Status:

```bash
# Listar containers em execução
docker-compose ps

# Ver logs de um container
docker-compose logs backend
docker-compose logs -f nginx

# Monitorar todos os logs
docker-compose logs -f
```

#### 4. Acessar Aplicação:

- **Frontend**: http://localhost (porta 80)
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **MailHog UI**: http://localhost:8025

#### 5. Executar Comandos nos Containers:

```bash
# Shell no container backend
docker-compose exec backend /bin/bash

# Executar comando específico
docker-compose exec backend python -m pytest

# PostgreSQL shell
docker-compose exec postgres psql -U financialuser -d financial_health
```

#### 6. Parar os Containers:

```bash
# Parar mas manter dados
docker-compose stop

# Parar e remover containers
docker-compose down

# Parar e remover volumes (cuidado!)
docker-compose down -v
```

### Configuração de Variáveis de Ambiente

Edite `.env` para customizar:

```env
# Database
DB_USER=financialuser
DB_PASSWORD=securepwd123
DB_NAME=financial_health

# Application
ENVIRONMENT=development
DEBUG=false
JWT_SECRET=sua-chave-secreta

# Email
SENDER_EMAIL=noreply@example.com
RECIPIENT_EMAIL=seu-email@example.com
```

### Health Checks

Todos os containers possuem health checks:

```bash
# Verificar status de saúde
docker-compose ps

# Backend health check manual
curl http://localhost:8000/docs

# PostgreSQL health check manual
docker-compose exec postgres pg_isready -U financialuser

# Redis health check manual
docker-compose exec redis redis-cli ping
```

### Troubleshooting

#### Container não inicia:
```bash
# Verificar logs
docker-compose logs backend

# Reconstruir imagem
docker-compose build --no-cache
```

#### Erro de conexão com PostgreSQL:
```bash
# Aguardar database estar pronto
docker-compose up postgres -d
sleep 10
docker-compose up -d
```

#### Porta já em uso:
```bash
# Mudar porta no .env
BACKEND_PORT=8001
NGINX_PORT=8080

# Reconstuir
docker-compose down
docker-compose up -d
```

### Testing no Docker

```bash
# Executar testes Python
docker-compose exec backend python -m pytest server/tests/

# Com cobertura
docker-compose exec backend python -m pytest server/tests/ --cov=server --cov-report=html

# Testes específicos
docker-compose exec backend python -m pytest server/tests/test_main.py::TestHealthEndpoint
```

### Dados de Exemplo

O `scripts/init-db.sql` cria automaticamente:
- Schema público
- Tabelas: users, finances, audit_logs
- Índices para performance
- Usuário de teste: `testuser` / `test@financial-health.local`

### Segurança

Para produção:

1. Alterar `JWT_SECRET` em `.env`
2. Usar SMTP com autenticação real (não MailHog)
3. Configurar HTTPS em nginx
4. Usar secrets do Docker Swarm ou Kubernetes
5. Limpar `DEBUG=false`
6. Configurar CORS apropriadamente

---

## Integração Completa

### Workflow Recomendado:

1. **Desenvolvimento Local**: `docker-compose up -d`
2. **Commit & Push**: Para o branch
3. **Jenkins Pipeline**:
   - Testa código
   - Build Docker image
   - Push para Docker Hub
4. **Deploy**: Usar imagem do Docker Hub em produção

### CI/CD Flow:

```
GitHub Push
    ↓
Jenkins Pipeline Started
    ↓
Checkout Code
    ↓
Run Tests (pytest)
    ↓
Build Docker Image
    ↓
Push to Docker Hub
    ↓
Send Email Notification
    ↓
Complete ✓
```

---

## Referências

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Docker Hub](https://hub.docker.com/)

---

## Suporte

Para problemas ou dúvidas:

1. Verificar logs: `docker-compose logs -f`
2. Validar `.env` com `.env.example`
3. Verificar permissões e portas disponíveis
4. Consultar documentação oficial dos serviços


# frpc-in-docker是什么
利用Docker快速部署Frpc

> 更新时间 2024-10-30

# 使用说明

## 安装Docker
```bash
# 国外机
wget -qO- https://get.docker.com/ | sh 

# 国内机
curl -sSL https://get.daocloud.io/docker | sh 
```

## 拉取镜像
```bash
docker pull ruiny/frpc
```

如果需要特定版本，可以使用标签：
```bash
docker pull ruiny/frpc:0.59.0
docker pull ruiny/frpc:0.44.0
```

## 构建自定义版本

### 方式一：使用Makefile（推荐）
```bash
# 查看所有可用命令
make help

# 构建默认版本 (amd64)
make build

# 构建指定版本
make build FRP_VERSION=0.59.0

# 构建ARM64版本
make build-arm64

# 运行容器
make run

# 查看日志
make logs

# 停止容器
make stop
```

### 方式二：直接使用docker build
```bash
# 构建指定版本
docker build --build-arg FRP_VERSION=0.59.0 -t ruiny/frpc:0.59.0 .

# 构建ARM架构版本
docker build --build-arg FRP_VERSION=0.59.0 --build-arg TARGETARCH=arm64 -t ruiny/frpc:arm64 .
```

## 准备配置文件
```bash
mkdir -p /var/frp/conf /var/frp/log && \
cd /var/frp/conf && \
wget https://raw.githubusercontent.com/ruinny/frpc-in-docker/master/frpc.ini
```

### 根据需要修改配置文件
`nano /var/frp/conf/frpc.ini` 

## 启动镜像（docker run方式）
```bash
docker run --name frpc --restart=always -d --network host \
  -v /var/frp/conf/frpc.ini:/var/frp/conf/frpc.ini \
  -v /var/frp/log:/var/frp/log \
  ruiny/frpc
```

## 使用Docker Compose（推荐）
创建 `docker-compose.yml` 文件：
```yaml
services:
  frpc:
    image: ruiny/frpc
    container_name: frpc
    restart: always
    network_mode: host
    volumes:
      - /var/frp/conf/frpc.ini:/var/frp/conf/frpc.ini
      - /var/frp/log:/var/frp/log
    healthcheck:
      test: ["CMD", "pgrep", "frpc"]
      interval: 30s
      timeout: 3s
      retries: 3
```

启动服务：
```bash
docker-compose up -d
```

## 查看日志
```bash
docker logs -f frpc
```

## 说明
- 配置文件存放在 `/var/frp/conf`
- 日志文件存放在 `/var/frp/log`
- 支持多架构：x86_64 (amd64), ARM64
- 容器以非root用户运行，更安全
- 内置健康检查功能
- 基于 Alpine Linux 3.19，镜像体积小


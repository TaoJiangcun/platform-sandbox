# Platform Sandbox

本项目模拟小红书 token 接口，仅用于本机联调，不校验真实授权凭据，也不会请求小红书。请只使用虚构的 `secret`、`auth_code` 和 `refresh_token`。

`POST /xhs/oauth/token` 同时处理首次获取和刷新。Semple 与沙箱运行在同一主机时，两个 URL 配置键可指向同一地址：Docker 部署使用 `http://127.0.0.1:18080/xhs/oauth/token`，直接运行 Java 使用 `http://127.0.0.1:8080/xhs/oauth/token`。JSON 请求包含 `app_id`（字符串或整数）、`secret`，以及二选一的 `auth_code` 或 `refresh_token`。首次请求示例：

```json
{"app_id":"123","secret":"test-secret","auth_code":"test-code"}
```

成功响应在 `data.access_token` 返回新值，并附上 Semple 发起刷新所需的模拟 `data.refresh_token`。每次成功签发都会替换该应用在 Redis 中的当前 access token。项目未实现其他需要校验 token 的业务接口。运行后可从 `/v3/api-docs` 查看接口文档。

## Docker 部署：使用已有的 `elated_kare`（PowerShell）

需要 Java 21、Docker，以及正在运行的 `elated_kare` Redis 容器。先打包并构建镜像：

```powershell
.\mvnw.cmd package
docker build -t platform-sandbox:local .
```

首次部署时创建网络，并接入 Redis，无需重启或公开 Redis 端口：

```powershell
docker network create platform-sandbox-net
docker network connect platform-sandbox-net elated_kare
```

启动沙箱。宿主机只开放回环地址上的 HTTP 端口：

```powershell
docker run -d --name platform-sandbox-app `
  --network platform-sandbox-net `
  -p 127.0.0.1:18080:8080 `
  -e SPRING_DATA_REDIS_HOST=elated_kare `
  -e SPRING_DATA_REDIS_PORT=6379 `
  platform-sandbox:local
```

可用 `docker stop platform-sandbox-app` 停止沙箱，再用 `docker start platform-sandbox-app` 启动；不影响 Redis。

## 本机启动与测试（PowerShell）

需要 Java 21 和 Docker。启动一个临时 Redis（主机端口由 Docker 分配）：

```powershell
$sandboxRedis = docker run --rm -d -p 127.0.0.1::6379 redis:7.4
$sandboxRedisPort = (docker port $sandboxRedis 6379/tcp).Split(':')[-1]
$env:SPRING_DATA_REDIS_PORT = $sandboxRedisPort
./mvnw.cmd spring-boot:run
```

退出应用后，可复用同一个临时 Redis 跑完整测试并清理：

```powershell
$env:SANDBOX_TEST_REDIS_PORT = $sandboxRedisPort
./mvnw.cmd clean verify
docker stop $sandboxRedis
Remove-Item Env:SANDBOX_TEST_REDIS_PORT,Env:SPRING_DATA_REDIS_PORT
```

未设置 `SANDBOX_TEST_REDIS_PORT` 时，构建跳过真实 Redis 集成测试，不会连到本机其他 Redis 实例。

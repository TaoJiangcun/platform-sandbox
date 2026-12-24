- 26-12-20
- 标题：创建项目纲要
- 任务：按 AGENTS/AGENT.md 登记并回填进度，创建 AGENTS/AGENT/CONTENT.md；验收时核对文件路径、Markdown 标题及用户指定的正文，仅修改这两个文档。
- 状态：已完成

---
- 26-12-20
- 标题：关联 GitHub 远程仓库
- 任务：按 AGENTS/AGENT.md 登记并回填进度；设置本地 Git 的 origin 为 git@github.com:TaoJiangcun/platform-sandbox.git，核对读取和推送地址；不提交或推送。
- 状态：已完成

---
- 26-12-20
- 标题：实现小红书沙箱 access token 接口
- 任务：按公共约定和 Controller 注解规范添加 Java 21/Spring Boot/Maven Wrapper 最小骨架、统一 POST 接口、Redis 轮换逻辑及联调测试；用本机临时 Docker Redis 验证首次签发、同路由刷新、同应用替换与应用隔离；不修改 Semple、不提交或推送。
- 状态：未完成（实现已完成，联调验收未齐）。部署记录已确认首次签发、同路由刷新及 Redis 写入；同应用替换与应用隔离已有集成测试，但未找到通过记录，本次 Docker 不可用，未能补验。

---
- 26-12-20
- 标题：容器化部署沙箱并连接现有 Redis
- 任务：添加 Dockerfile、构建上下文白名单和 README 部署说明；通过 Docker 自定义网络连接运行中的 elated_kare，在宿主机 127.0.0.1:18080 验证 token 签发及 Redis 连通；不重启 Redis、不映射其端口、不修改 Semple、不提交或推送。
- 状态：已完成。镜像构建成功，platform-sandbox-app 正在运行；已通过 HTTP 首次签发、同路由刷新及直接读取 elated_kare 验证，临时测试键已清理。Redis 未重启，6379 未映射到宿主机。

---
- 26-12-21
- 标题：将项目推送到 GitHub
- 任务：按 AGENTS/AGENT.md 登记进度，合并本地与 GitHub main 的独立历史，除本条进度记录外保留本地项目文件；验证两边的原提交均被保留、项目文件未被意外改动，并确认 GitHub main 已更新。
- 状态：已完成。已验证合并提交 704d4f9 保留两边的原提交，除本条记录外项目内容不变，并确认合并提交已推送至 GitHub main。

---
- 26-12-21
- 标题：统一进度记录格式
- 任务：按新版 AGENTS/AGENT.md 将 PROGRESS.md 的历史记录统一为四行 Markdown 列表，保留原有内容与完成状态；验收时核对全部记录的字段顺序与格式，并确认本次仅修改 PROGRESS.md。
- 状态：已完成

---
- 26-12-21
- 标题：修正小红书沙箱 access token 任务状态
- 任务：按 AGENTS/AGENT.md 核对原任务的实现和验收证据，仅更新 PROGRESS.md 中该任务的状态并回填本条记录，保留其他既有内容。
- 状态：已完成。已核对原任务状态与现有验收证据一致，其他既有记录未改动。

---
- 26-12-21
- 标题：添加小红书沙箱钱包建表脚本
- 任务：按 AGENTS/AGENT.md 登记进度，在 sql/xhs_wallet_schema.sql 编写 MySQL 8.0 账户、钱包、资金类型余额、流水四表 DDL；核对字段、关联、资金类型及唯一约束，并尝试在隔离的 MySQL 实例验证，不接入应用或修改现有数据库。
- 状态：未完成（脚本已编写，四表、字段及约束静态核对通过；本机未发现 MySQL 实例，Docker 引擎未运行，未执行实库建表验证）。

---

- 26-12-21
- 标题：接入现有 MySQL 和 Redis 容器
- 任务：按 AGENTS/AGENT.md 登记进度；修改 pom.xml、application.yml 与 README.md，为沙箱配置 MySQL 数据源、Redis 和只读健康检查；通过专用 Docker 网络部署应用，使用单独的只读 MySQL 账号，验证现有 MySQL 和 Redis 连接，不重建原容器、不执行建表脚本或改动业务数据。
- 状态：已完成。应用容器已启动；`/actuator/health` 的 `db` 和 `redis` 均为 `UP`，并确认原容器及数据卷保留、MySQL 账号仅有 `jiangcun` 的读取权限、钱包表未创建。Maven 构建通过，使用隔离的 Redis 完整执行 3 个测试，均通过。

---

- 26-12-21
- 标题：重构小红书沙箱 access token 分层
- 任务：按公共约定和 Controller 注解规范调整 XhsTokenController、XhsTokenService 及相关测试；Controller 仅绑定请求、委托和映射 HTTP 响应，Service 公开方法编排流程、私有方法执行；在隔离 Redis 上验证签发、刷新、路由契约及错误处理不变。
- 状态：已完成。使用独立临时 Redis 运行 Maven Wrapper 的 `clean verify`，5 个测试全部通过、无跳过；覆盖首次签发、同路由刷新、同应用替换、应用隔离、OpenAPI 契约和错误处理。临时 Redis 已清理。

---

- 26-12-21
- 标题：实现小红书沙箱充值转账
- 任务：按公共约定和 Controller 注解规范修改 Token 服务并新增转账 Controller、DTO、授权配置、业务服务及 JDBC Mapper，补充 README 和测试。复用现有四表；验证 token、账户权限、请求幂等、两侧余额锁和双流水事务，以及 Semple 响应契约；使用隔离的 MySQL/Redis，不修改现有部署或业务数据库。
- 状态：已完成。隔离 MySQL 8.4 和 Redis 上执行 Maven Wrapper 的 `clean verify`，14 个测试全部通过、无跳过，覆盖授权、资金池校验、并发幂等与防超扣、第二条流水失败时的整笔回滚及 OpenAPI 契约。临时容器已清理，未修改现有部署或业务数据库。

---

- 26-12-21
- 标题：切换应用至现有 platform-sandbox 数据库
- 任务：按 AGENTS/AGENT.md 登记进度；更新 README 的 Docker 部署示例，为现有应用账号添加目标库只读权限，以现有镜像和网络重新部署应用。验收时确认 MySQL 实际会话进入 `platform-sandbox`，应用的 MySQL、Redis 健康检查均为 `UP`，原 MySQL 和 Redis 容器保持不变；不建表、不写入业务数据、不开放转账写权限。
- 状态：已完成。MySQL 会话确认应用已连接 `platform-sandbox`，健康检查中 `db` 和 `redis` 均为 `UP`；MySQL 和 Redis 容器未重启或替换，旧应用容器已停用并保留以便回滚。目标库仅授予读取权限，未建表、未写入业务数据。

---

- 26-12-21
- 标题：实现小红书沙箱退款转账
- 任务：按公共约定和 Controller 注解规范修改退款授权配置、转账 Service、Controller 接口说明、README 和集成测试；复用现有路由及鉴权、金额校验、幂等、双钱包余额锁和事务流水；在隔离 MySQL/Redis 验证授权的子账户可退回主账户钱包，未授权、非法金额及余额不足无记账，重试不重复扣款，事务失败整笔回滚且充值行为不变。不修改现有部署或业务数据库。
- 状态：已完成。隔离 MySQL 8.4 和 Redis 7 上执行 Maven Wrapper 的 `clean verify`，20 个测试全过、无跳过，覆盖退款鉴权、钱包状态及资金池、并发防超扣、幂等重试、写入失败回滚、充值回归和 OpenAPI 契约。临时容器已清理，未修改现有部署或业务数据库。

---

- 26-12-21
- 标题：重塑小红书沙箱 Token Controller 与 Service
- 任务：按公共约定和 Controller 注解规范调整 XhsTokenController、XhsTokenService 及 Token 单元与集成测试；Controller 只绑定请求、委托和组装 HTTP 响应，Service 公开方法只编排，私有方法处理校验、Redis 读写和结果构造。使用隔离 Redis/MySQL 运行 Maven `clean verify`，核对接口、签发与刷新、鉴权和转账回归；不修改现有部署或数据库。
- 状态：已完成。隔离 Redis 7 和 MySQL 8.4 上执行 `mvnw.cmd clean verify`，23 个测试全部通过、无跳过，覆盖 HTTP 状态与缓存头、签发与刷新、无效令牌校验、OpenAPI 契约和转账回归。临时容器已清理，现有部署和数据库未改动。

---

- 26-12-21
- 标题：重塑小红书沙箱转账 Controller 与 Service
- 任务：按公共约定和 Controller 注解规范重构 XhsTransferController、XhsTransferService，补充转账集成测试。Controller 只绑定请求、委托和返回 HTTP 响应，Service 公开方法只编排，鉴权、校验、事务记账与结果构造由私有方法负责。在隔离 Redis/MySQL 上运行 `mvnw.cmd clean verify`，确认接口契约、校验顺序、充值退款、幂等、并发锁与回滚不变；不修改现有部署或业务数据库。
- 状态：已完成。隔离 Redis 7 和 MySQL 8.4 上执行 `mvnw.cmd clean verify`，24 个测试全部通过、无跳过（含 15 个转账集成测试），覆盖 HTTP/OpenAPI 契约、先鉴权后解析、严格 JSON 校验、充值退款、幂等、并发防超扣及写入失败回滚。临时容器已清理，现有部署和业务数据库未改动。

---

- 26-12-21
- 标题：补充项目纲要的 Token 与转账说明
- 任务：按 AGENTS/AGENT.md 登记并回填进度；在 CONTENT.md 补充两个接口的 HTTP 入口、代码入口和联调用途。对照 Controller、Service 和 README 核对路由、功能与限制，验证 Markdown 链接有效且本次只改动 CONTENT.md 和 PROGRESS.md。
- 状态：已完成。已对照 Controller、Service 和 README 核对描述，5 个 Markdown 链接均有效，`git diff --check` 通过，仅修改这两个文档。

---

- 26-12-22
- 标题：补齐 Java 方法注释
- 任务：按 AGENTS/AGENT.md 为 src/main/java 和 src/test/java 中显式声明的方法及构造器添加中文注释，保留方法间空行及现有实现和 OpenAPI 注解；核对方法注释覆盖率及纯注释差异，运行不依赖 MySQL/Redis 的现有单元测试验证编译与回归。
- 状态：已完成。Java 语法树检查确认 96 个显式声明的方法及构造器均有 Javadoc，相邻方法之间保留空行；源码差异仅包含注释，`git diff --check` 通过。Maven 单元测试 7 个全部通过；未运行依赖 MySQL/Redis 的集成测试。

---

- 26-12-22
- 标题：补充小红书聚光 API 请求与响应格式
- 任务：按 AGENTS/AGENT.md 登记并回填进度；仅在 markdown/平台API调用清单.md 的小红书聚光章节补充四类调用的 Semple 请求、响应和状态判定示例，以及当前沙箱覆盖范围。对照 Semple 源码核对字段与配置键，验证 JSON 示例、章节内链接和文档差异，不修改代码或调用外部接口。
- 状态：已完成。已对照 Semple 源码核对配置键、请求与响应字段及状态判定；11 个 JSON 示例可解析、4 个章节内链接有效，其他平台章节未变，`git diff --check` 通过。未修改代码或调用外部接口。

---

- 26-12-22
- 标题：拆分小红书沙箱首次获取与刷新 Token 接口
- 任务：按公共约定与 Controller 注解规范修改沙箱 Token Controller、Service、请求 DTO、相关测试、README 和项目纲要。保留首次获取路由并新增刷新路由，分别校验授权码和刷新令牌；保持成功响应与 Redis 轮换行为。在隔离 Redis/MySQL 上验证两条路由、错误请求、OpenAPI 契约和转账回归，不修改 Semple 配置或现有部署。
- 状态：已完成。隔离 Redis 7 和 MySQL 8.4 上执行 `mvnw.cmd clean verify`，25 个测试全部通过、无跳过，覆盖两条路由、混传和错传凭据拒绝、令牌轮换及应用隔离、OpenAPI 和转账回归；`git diff --check` 通过。临时容器已清理，Semple 配置和现有部署未改动。

---

- 26-12-22
- 标题：撤销小红书沙箱 Token 接口拆分
- 任务：按公共约定和 Controller 注解规范撤销上一任务对 Token Controller、Service、请求 DTO、测试、README 和项目纲要的改动，恢复同一 POST 路由处理首次获取和刷新。核对差异范围，在隔离 Redis/MySQL 上验证原接口、OpenAPI 和转账回归，保留原有文档改动，不改现有部署。
- 状态：已完成。源码、测试、README 和项目纲要均已恢复到拆分前，移除了新增的刷新 DTO；原有 API 清单改动未变。隔离 Redis 7 和 MySQL 8.4 上执行 `mvnw.cmd clean verify`，24 个测试全部通过、无跳过，覆盖同路由获取和刷新、OpenAPI 和转账回归。`git diff --check` 通过，临时容器已清理，现有部署未改动。

---

- 26-12-22
- 标题：拆分小红书 Token 与转账 Service 接口和实现
- 任务：按 AGENTS/AGENT.md 和公共约定，在 service 保留 XhsTokenService、XhsTransferService 的公开方法契约及 Token 返回类型，在 service.impl 放置 Spring 实现；调整直接构造 Token Service 的单元测试。核对调用方仍依赖接口、原有业务逻辑和 mysql profile 不变，在隔离 Redis/MySQL 上运行 Maven 全量回归，不修改现有部署或业务数据。
- 状态：已完成。核对两个实现仅有接口拆分所需的结构调整，原有业务逻辑和 mysql profile 不变，Controller 仍按接口注入。隔离 Redis 7 和 MySQL 8.4 上执行 `mvnw.cmd clean verify`，24 个测试全部通过、无跳过；`git diff --check` 通过。临时容器已清理，现有部署和业务数据未改动。

---

- 26-12-22
- 标题：编写小红书主子账户迁移 SQL
- 任务：按 AGENTS/AGENT.md 登记进度，在 sql 目录新增 MySQL 8.0.16+ 存量迁移脚本，为 xhs_account 添加可空主账户 ID、普通索引和自关联外键，附上存量数据核对说明；核对差异并在隔离 MySQL 验证多个子账户可挂同一主账户、无效引用被拒绝且原有钱包关系不变。不修改原建表脚本、应用代码或现有数据库。
- 状态：已完成。隔离 MySQL 8.4.13 验证迁移保留原有账户、钱包及余额，同一主账户可挂多个子账户，不存在的主账户引用、删除仍有子账户的主账户及重复开钱包均被拒绝。差异检查通过，临时容器已移除，未修改现有数据库。

---

- 26-12-22
- 标题：实现小红书沙箱转账查单
- 任务：按公共约定和 Controller 注解规范修改转账 Controller、Service 接口与实现、钱包 Mapper，新增查单 DTO，补充转账集成测试、README、项目纲要及平台 API 清单。复用沙箱令牌和主账户授权，按主账户及请求单号只读查询同单号双边流水并核对交易钱包；双边匹配返回 SUCCESS，其余查询失败，不推断 FAIL 或 PROCESSING。验证 JSON、账户隔离、充值退款查单、不完整流水、OpenAPI 及原转账回归；不改 SQL 表结构、现有部署或业务数据库。
- 状态：已完成。隔离 MySQL 8.4 和 Redis 7 上执行 `mvnw.cmd clean verify`，28 项测试全部通过、无跳过，覆盖查单报文、充值及退款、授权隔离、非交易钱包、缺失或不匹配的双边流水、OpenAPI 和现有转账回归。`git diff --check` 通过，临时容器已清理，未改现有部署或业务数据库。

---

- 26-12-22
- 标题：实现小红书沙箱账户与钱包余额查询
- 任务：按公共约定和 Controller 注解规范新增钱包余额查询路由及 DTO，修改转账 Controller、Service 接口与实现、钱包 Mapper 和行类型，补充集成测试、README、项目纲要与平台 API 清单。按调用方授权和虚拟卖家 ID 列表只读查询各资金类型余额，验证 Semple 报文、批量查询、权限隔离、异常请求、不修改记账数据、OpenAPI 和原转账回归；不修改 SQL 表结构、现有部署或业务数据库。
- 状态：已完成。隔离 MySQL 8.4 和 Redis 7 上执行 `mvnw.cmd clean verify`，31 项测试全部通过、无跳过；覆盖批量报文、精度及缺项补零、调用方与钱包权限、异常输入、余额及流水不变、OpenAPI 和原接口回归。`git diff --check` 及文档 JSON 检查通过，临时容器已清理，未改表结构、现有部署或业务数据库。

---


- 26-12-22
- 标题：补全项目纲要
- 任务：按 AGENTS/AGENT.md 在现有 CONTENT.md 补齐沙箱覆盖范围、启动依赖、账户与钱包模型、迁移与授权边界、接口入口及联调资料；对照仓库源码、SQL、README 和已核对的 Semple 配置键验证内容与文档链接，仅修改 CONTENT.md 和本条进度记录。
- 状态：已完成。已对照源码、SQL 和 README 核对覆盖范围、数据模型及授权边界；验证 4 条路由、5 个 Semple 配置键和 12 处 Markdown 链接，`git diff --check` 通过。历史进度保留；未修改代码、运行服务或访问数据库。

---

- 26-12-23
- 标题：盘点沙箱现有 SQL
- 任务：按 AGENTS/AGENT.md 登记并回填进度；只读核对沙箱 SQL 文件、应用配置和 README，在 markdown/沙箱SQL清单.md 用表格记录脚本用途、对象、执行顺序和注意事项。核对文件覆盖、表与约束、相对链接及文档差异；不执行 SQL，不访问数据库，不修改脚本或应用代码。
- 状态：已完成。已核对 3 个 SQL 文件、4 张钱包表及迁移约束、Semple 导出中的 317 条建表与 317 条删表语句；4 个相对链接、3 个 Markdown 表格及差异空白检查通过。未执行 SQL、访问数据库或修改脚本和应用代码。

---

- 26-12-23
- 标题：清理沙箱导出的不可用业绩报表记录
- 任务：按 AGENTS/AGENT.md 登记与回填进度，仅移除 sql/semple_manager.sql 中五张已核对业绩报表的 deleted=0 数据；保留可用记录、表结构及其余 SQL。逐表核对过滤计数和字节数，核验输出完整且原导出可恢复；不执行 SQL、不访问数据库、不提交。
- 状态：已完成。逐表核对删除 38,058,989 条不可用记录；独立复核新导出保留 1,178 条有效业绩报表记录和 366 条建表语句，其余 SQL 按原字节保留。文件由 9,096,980,799 字节降至 189,732,789 字节。确认原导出可从 Git 索引恢复；未执行 SQL、访问数据库或提交。

---

- 26-12-23
- 标题：重写沙箱 SQL 字段清单
- 任务：按 AGENTS/AGENT.md 登记与回填进度，整篇替换 markdown/沙箱SQL清单.md；沿用清单中的四张沙箱钱包表范围，按表名标题与字段、类型、注释、备注四列列出字段，标明迁移新增列。不修改 SQL 或应用代码；对照建表、迁移脚本及 Markdown 格式核验。
- 状态：已完成。已对照建表和迁移脚本核验 4 张表共 25 个字段的顺序、类型、可空性及 SQL 原有注释；四列表格格式及差异空白检查通过。本任务未执行或修改 SQL，未修改应用代码。

---

- 26-12-23
- 标题：拆分 Semple 沙箱 SQL 导出
- 任务：按 AGENTS/AGENT.md 登记与回填进度，将已清理的 sql/semple_manager.sql 拆为 semple_manager_schema.sql 和 semple_manager_data.sql；分别保留结构、数据库对象和导入数据，核对导入顺序、语句归属及拆分前后字节完整性，不执行 SQL 或修改数据库。
- 状态：已完成。结构文件保留 366 张表、1 个函数、7 个存储过程和 2 个仅在 UPDATE/DELETE 时触发的触发器；数据文件保留 282 张表的 513,703 条 INSERT，并独立设置字符集和外键检查。已逐表核对语句归属、计数及原始字节重组摘要；核验后移除原合并文件。先导入结构、再导入数据；未实际导入或修改数据库。

---

- 26-12-24
- 标题：拆分小红书模块并建立三个模块骨架
- 任务：按项目协作协议、公共分层约定和现有 Controller 接口约定，将小红书源码与对应测试归入独立包，在同一 Spring Boot 应用中建立巨量、腾讯和资金引擎模块包，更新 README 和项目纲要。保持现有路由、报文、配置、SQL 和入库行为；检查迁移差异与文档链接，并运行可用回归，不访问既有业务数据库。
- 状态：未完成（真实入库集成测试未运行）。模块拆分已实现，21 个 Java 源文件和测试文件仅修改包声明及导入；文档链接与 `git diff --check` 通过。临时 JDK 21 上执行 Maven `clean verify` 构建成功，7 个单元测试通过；没有隔离 Redis/MySQL，23 个集成测试按条件跳过。临时应用验证默认 profile 仅注册 Token 路由、`mysql` profile 注册原 4 条路由，随后已关闭；未访问既有 Redis/MySQL，也未更改 SQL。

---

- 26-12-24
- 标题：清理模块迁移后残留的空目录
- 任务：按项目协作协议，仅清理主源码 `com/example/project` 下四个模块之外的空目录；验证四个模块、启动类和源码文件不变。
- 状态：已完成。删除 5 个旧分层目录及其 3 个空子目录；核对仅保留四个模块目录和启动类，22 个源码文件的路径与内容均未变化。

---

- 26-12-24
- 标题：清理待提交的大型 SQL 并拆分数据导出
- 任务：按 AGENTS/AGENT.md 登记与回填进度；将原始大体积 SQL 从当前分支的未推送历史移除，按完整 SQL 语句将数据导出拆为两份并说明导入顺序，保留原有模块和结构改动。验证数据可无损重组、两个 Git 文件均小于 GitHub 限制、待推送历史无超限对象；仅重新提交，不推送、不访问数据库。
- 状态：已完成。按完整 INSERT 语句拆分，513,703 条 INSERT 保持原序；本地文件和 Git 暂存对象均已分别验证可逐字节重组。两份 Git 文件分别为 94,339,440 和 94,162,491 字节，待提交树无超限文件，应用代码及结构脚本未变。未执行 SQL 或访问数据库。

---

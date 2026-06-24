# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概览

WebStack-Hugo 是一个 Hugo 主题，用于生成纯静态、响应式的网址导航站点。仓库本身是主题目录，`exampleSite/` 提供可运行示例站点与默认内容。

核心数据流：

- `exampleSite/config.toml` 定义站点参数、资源路径、SEO、天气、一言、夜间模式、预加载、页脚等主题开关。
- `exampleSite/data/webstack.yml` 是导航卡片的主数据源；支持两种结构：
  - 直接在 `taxonomy` 下配置 `links`，渲染为一级分组。
  - 在 `taxonomy` 下配置 `list`，每个 `term` 再包含 `links`，渲染为二级分组并同步生成侧边栏锚点。
- `exampleSite/data/headers.yml` 生成顶部导航菜单。
- `exampleSite/data/friendlinks.yml` 生成首页底部友情链接。
- `layouts/index.html` 只编排 partial，首页实际结构分布在 `layouts/partials/`。
- `static/assets/` 存放前端静态资源（CSS、JS、Font Awesome、图片、logo 等），模板通过 `absURL "assets/..."` 引用。

## 常用命令

本仓库没有 `package.json`，没有 npm/yarn/pnpm 构建、lint 或测试脚本；主要使用 Hugo 命令验证。

要求 Hugo 版本与部署配置保持一致：`0.122.0`（见 `netlify.toml` 和 `.github/workflows/hugo.yml`）。

```bash
# 查看 Hugo 是否可用
hugo version

# 本地启动示例站点（在仓库根目录执行）
cd exampleSite && hugo server --themesDir ../.. --baseURL http://localhost:1313/

# 本地构建示例站点（输出到 exampleSite/public）
cd exampleSite && hugo --themesDir ../.. --baseURL http://localhost:1313/

# 清理本地构建产物
rm -rf exampleSite/public
```

Netlify 使用的构建方式会先把当前主题链接到父级 `themes/WebStack-Hugo`，再从 `exampleSite` 构建：

```bash
mkdir -p ../themes && ln -sfn "$PWD" ../themes/WebStack-Hugo \
  && cd exampleSite \
  && hugo --themesDir ../../themes --baseURL "${DEPLOY_PRIME_URL:-$URL}"
```

GitHub Actions 的发布流程会把 `exampleSite/*` 复制到仓库根目录后执行：

```bash
hugo --themesDir ../ --baseURL https://shenweiyan.github.io/WebStack-Hugo/
```

## 架构与修改入口

### 首页渲染

`layouts/index.html` 按顺序引入：

1. `header.html`：HTML head、CSS/JS 基础资源、统计与 Fancybox 开关。
2. `sidebar.html`：根据 `webstack.yml` 的 `taxonomy/list/term` 生成左侧分类导航。
3. `content_header.html`：顶部导航、移动端菜单、和风天气、一言。
4. `content_search.html`：首页大搜索框和搜索引擎分组。
5. `content_main.html`：导航卡片主体与友情链接。
6. `content_footer.html`：右下工具按钮、页脚版权。
7. `modal_search.html`：弹窗搜索。
8. `footer.html`：前端脚本、侧边栏行为、平滑滚动、夜间模式切换。

### 数据约定

`webstack.yml` 中每个链接通常包含：

- `title`：卡片标题。
- `logo`：可为远程 URL，或相对于 `params.logosPath` 的文件名。
- `url`：目标链接。
- `description`：卡片描述和 tooltip 文案。
- `qrcode`（可选）：存在时卡片不直接跳转，而是显示二维码 tooltip；同样支持远程 URL 或 `params.logosPath` 下的文件名。

模板使用 `md5 taxonomy/term` 生成锚点 ID，因此侧边栏和内容区的分类名需要保持一致地来自同一份 `webstack.yml` 数据。

### 配置与资源

- 站点 logo、favicon、搜索背景图、默认卡片 logo 等都从 `exampleSite/config.toml` 的 `[params.images]` 和 `[params]` 读取。
- 导航卡片 logo 默认放在 `static/assets/images/logos/`，由 `params.logosPath = "assets/images/logos"` 控制。
- 样式优先改 `static/assets/css/custom-style.css`；第三方库或压缩资源通常不要无谓重排。
- 搜索框的搜索引擎列表硬编码在 `content_search.html` 和 `modal_search.html`，如新增/修改搜索源通常两个文件都要同步。
- 夜间模式逻辑在 `footer.html`；默认初始模式由 `config.toml` 的 `params.nightMode` 控制。

## 页面与内容

- 普通内容页走 `layouts/_default/single.html`，示例为 `exampleSite/content/about.md`。
- Markdown 图片渲染由 `layouts/_default/_markup/render-image.html` 接管；当 `params.fancybox = true` 时会包裹 Fancybox 灯箱结构。

## 部署说明

- Netlify 配置在 `netlify.toml`，发布目录是 `exampleSite/public`。
- GitHub Pages 工作流在 `.github/workflows/hugo.yml`，只在 `main` push 时运行，使用 `peaceiris/actions-hugo@v2` 和 `peaceiris/actions-gh-pages@v3`。

## 验证注意事项

- 本地当前环境可能没有安装 `hugo`；若 `hugo: command not found`，需先安装 Hugo 0.122.0 再运行上述命令。
- 没有自动化测试或单测入口；修改模板、数据或样式后，以 `hugo server` 预览和 `hugo` 构建是否成功作为主要验证方式。

#Requires -Version 5.1
<#
.SYNOPSIS
    18-机器学习与统计方法：notebooks 扁平化 + docs/01 扁平归并的迁移脚本。

.DESCRIPTION
    按 README/STYLE 约定的最终结构执行一次性迁移：
      1. 恢复 third_party/（IBM ML0101EN 6 篇 + LIBSVM 3.12）；
      2. 6 篇 IBM 实验从 notebooks/ 根目录归位，保留上游原名；
      3. 7 篇自有 notebook 扁平化为 NN.主题.ipynb；
      4. 7 篇算法笔记 + 4 篇碎片笔记迁入 docs/01-机器学习基础/（保持扁平，续编 11—21）；
      5. 17 张图片统一改名为 data/images/<topic>_figNN.png；
      6. 改写 notebook / 笔记中的数据与图片相对路径；
      7. 清理空目录与旧壳；
      8. 断链校验（图片、read_csv 数据文件）。

    默认 dry-run，只打印计划；加 -Execute 才真正改动工作区。
    所有 git mv 走 Git 索引，保留历史；未跟踪文件用 Move-Item。

.PARAMETER Execute
    真正执行。缺省只打印计划。

.PARAMETER ExportAttachments
    额外把 00.机器学习课程笔记.ipynb 里的 attachment 图片导出到 data/images/ 并改写引用。

.PARAMETER SkipLinkCheck
    跳过最后的断链校验。

.EXAMPLE
    # 先看计划
    powershell -ExecutionPolicy Bypass -File scripts\migrate_flat_notebooks.ps1

.EXAMPLE
    # 确认后执行
    powershell -ExecutionPolicy Bypass -File scripts\migrate_flat_notebooks.ps1 -Execute
#>
[CmdletBinding()]
param(
    [switch]$Execute,
    [switch]$ExportAttachments,
    [switch]$SkipLinkCheck,
    [string]$RepoRoot
)

$ErrorActionPreference = 'Stop'
if (-not $RepoRoot) { $RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path }
Set-Location -LiteralPath $RepoRoot

$utf8 = New-Object System.Text.UTF8Encoding($false)
$logPath = Join-Path $RepoRoot ("migration-log-{0}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
$script:planned = 0
$script:skipped = 0
$script:failed = 0

function Write-Log {
    param([string]$Message, [string]$Color = 'Gray')
    Write-Host $Message -ForegroundColor $Color
    if ($Execute) { [IO.File]::AppendAllText($logPath, $Message + "`r`n", $utf8) }
}

function Invoke-Op {
    param([string]$Description, [scriptblock]$Action)
    if ($Execute) {
        Write-Log "[执行] $Description" 'Cyan'
        & $Action
        $script:planned++
    }
    else {
        Write-Log "[计划] $Description" 'DarkGray'
        $script:planned++
    }
}

function Move-Tracked {
    param([string]$Source, [string]$Target)
    $src = Join-Path $RepoRoot $Source
    $dst = Join-Path $RepoRoot $Target
    if (-not (Test-Path -LiteralPath $src)) {
        if (Test-Path -LiteralPath $dst) {
            Write-Log "  · 已迁移，跳过：$Source" 'DarkYellow'
            $script:skipped++
            return
        }
        Write-Log "  ! 源不存在：$Source" 'Red'
        $script:failed++
        return
    }
    Invoke-Op ("{0} `"{1}`" `"{2}`"" -f $(if ($script:hasGit) { 'git mv' } else { 'Move-Item' }), $Source, $Target) {
        $parent = Split-Path -Parent $dst
        if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
        if ($script:hasGit) {
            & git -C $RepoRoot mv -- $src $dst | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "git mv 失败：$Source" }
        }
        else {
            Move-Item -LiteralPath $src -Destination $dst -Force
        }
    }
}

function Set-Replacements {
    param([string]$RelativePath, [object[]]$Pairs)
    $file = Join-Path $RepoRoot $RelativePath
    if (-not (Test-Path -LiteralPath $file)) {
        if (-not $Execute) { Write-Log "  · dry-run：迁移后才会改写 $RelativePath" 'DarkGray'; return }
        Write-Log "  ! 文件不存在，跳过：$RelativePath" 'DarkYellow'
        return
    }
    $text = [IO.File]::ReadAllText($file, [Text.Encoding]::UTF8)
    $original = $text
    foreach ($pair in $Pairs) {
        $count = ([regex]::Matches($text, [regex]::Escape($pair.Old))).Count
        if ($count -gt 0) {
            $text = $text.Replace($pair.Old, $pair.New)
            Write-Log ("  · {0}  {1} 处  {2} -> {3}" -f $RelativePath, $count, $pair.Old, $pair.New)
        }
    }
    if ($text -ne $original) {
        Invoke-Op "改写 $RelativePath" { [IO.File]::WriteAllText($file, $text, $utf8) }
    }
}

# ------------------------------------------------------------------ 前置检查

Write-Log "仓库根：$RepoRoot" 'White'
$hasGit = Test-Path -LiteralPath (Join-Path $RepoRoot '.git')
$script:hasGit = $hasGit
if (-not $hasGit) {
    Write-Log '警告：目录下没有 .git，git mv / git restore 不可用。' 'Yellow'
    Write-Log '      本次将以 Move-Item 迁移，Git 历史无法保留；建议先恢复 .git 再执行本脚本。' 'Yellow'
}
else {
    $branch = (& git -C $RepoRoot rev-parse --abbrev-ref HEAD).Trim()
    Write-Log "当前分支：$branch" 'White'
    if ($branch -eq 'HEAD') { throw '处于分离头指针，先切到分支再迁移。' }
}
if (-not $Execute) {
    Write-Log '当前为 dry-run；确认无误后加 -Execute。' 'Yellow'
}

# ------------------------------------------------------------------ 1. 恢复 third_party

Write-Log "`n== 1/8 恢复 third_party ==" 'White'
if ($hasGit) {
    Invoke-Op 'git restore --source=HEAD -- third_party' {
        & git -C $RepoRoot restore --source=HEAD -- third_party
        if ($LASTEXITCODE -ne 0) { throw 'third_party 恢复失败' }
    }
}
else {
    Write-Log '  · 无 Git，跳过 third_party 恢复；LIBSVM 改由下方移位。' 'DarkYellow'
}
$libsvm = Join-Path $RepoRoot 'third_party\libsvm-3.12'
$libsvmRoot = Join-Path $RepoRoot 'libsvm-3.12'
if ((Test-Path -LiteralPath $libsvm) -and (Test-Path -LiteralPath $libsvmRoot)) {
    $a = (Get-ChildItem -LiteralPath $libsvm -Recurse -File | Measure-Object).Count
    $b = (Get-ChildItem -LiteralPath $libsvmRoot -Recurse -File | Measure-Object).Count
    if ($a -eq $b -and $a -gt 0) {
        Invoke-Op "删除根目录重复副本 libsvm-3.12/（$a 个文件）" { Remove-Item -LiteralPath $libsvmRoot -Recurse -Force }
    }
    else {
        Write-Log "  ! 根目录 libsvm-3.12（$b 文件）与 third_party/libsvm-3.12（$a 文件）不一致，请人工确认后再删。" 'Red'
        $script:failed++
    }
}
elseif ((-not (Test-Path -LiteralPath $libsvm)) -and (Test-Path -LiteralPath $libsvmRoot)) {
    Invoke-Op 'Move-Item libsvm-3.12 -> third_party\libsvm-3.12' {
        $parent = Join-Path $RepoRoot 'third_party'
        if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
        Move-Item -LiteralPath $libsvmRoot -Destination $libsvm -Force
    }
}

# ------------------------------------------------------------------ 2. IBM 实验归位

Write-Log "`n== 2/8 IBM ML0101EN 6 篇归位 ==" 'White'
$ibm = @(
    @{ Src = 'notebooks\01_Reg-Simple-Linear-Regression-Co2-py-v1.ipynb';       Dst = 'third_party\ibm_ml0101en\ML0101EN-Reg-Simple-Linear-Regression-Co2-py-v1.ipynb' },
    @{ Src = 'notebooks\06_SVM-cancer-py-v1.ipynb';                             Dst = 'third_party\ibm_ml0101en\ML0101EN-Clas-SVM-cancer-py-v1.ipynb' },
    @{ Src = 'notebooks\07_Clus-DBSCN-weather-py-v1.ipynb';                     Dst = 'third_party\ibm_ml0101en\ML0101EN-Clus-DBSCN-weather-py-v1.ipynb' },
    @{ Src = 'notebooks\07_Clus-K-Means-Customer-Seg-py-v1.ipynb';              Dst = 'third_party\ibm_ml0101en\ML0101EN-Clus-K-Means-Customer-Seg-py-v1.ipynb' },
    @{ Src = 'notebooks\08_-RecSys-Content-Based-movies-py-v1.ipynb';           Dst = 'third_party\ibm_ml0101en\ML0101EN-RecSys-Content-Based-movies-py-v1.ipynb' },
    @{ Src = 'notebooks\08_RecSys-Collaborative-Filtering-movies-py-v1.ipynb';   Dst = 'third_party\ibm_ml0101en\ML0101EN-RecSys-Collaborative-Filtering-movies-py-v1.ipynb' }
)
foreach ($item in $ibm) {
    $src = Join-Path $RepoRoot $item.Src
    $dst = Join-Path $RepoRoot $item.Dst
    if (-not (Test-Path -LiteralPath $src)) { Write-Log "  · 已归位：$($item.Src)" 'DarkYellow'; continue }
    if (Test-Path -LiteralPath $dst) {
        $same = (Get-FileHash -LiteralPath $src).Hash -eq (Get-FileHash -LiteralPath $dst).Hash
        if ($same) {
            Invoke-Op "删除与上游一致的副本 $($item.Src)" { Remove-Item -LiteralPath $src -Force }
        }
        else {
            $alt = $item.Dst -replace '\.ipynb$', '-local.ipynb'
            Invoke-Op "内容不同，保留为 `"$alt`"（需在 THIRD-PARTY.md 记一行）" {
                Move-Item -LiteralPath $src -Destination (Join-Path $RepoRoot $alt) -Force
            }
        }
        continue
    }
    Invoke-Op "Move-Item `"$($item.Src)`" -> `"$($item.Dst)`"" {
        $parent = Split-Path -Parent $dst
        if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
        Move-Item -LiteralPath $src -Destination $dst -Force
    }
}

# ------------------------------------------------------------------ 3. 自有 notebook 扁平化

Write-Log "`n== 3/8 自有 notebook 扁平化 ==" 'White'
Move-Tracked 'notebooks\00_basics\00_course_notes.ipynb'              'notebooks\00.机器学习课程笔记.ipynb'
Move-Tracked 'notebooks\00_basics\01_机器学习概述.ipynb'               'notebooks\01.机器学习概述.ipynb'
Move-Tracked 'notebooks\01_LinearRegression\02_单变量线性回归.ipynb'    'notebooks\02.简单线性回归.ipynb'
Move-Tracked 'notebooks\01_LinearRegression\03_多变量线性回归.ipynb'    'notebooks\03.多元线性回归.ipynb'
Move-Tracked 'notebooks\02_K-NearestNeighbor\02_KNN算法.ipynb'        'notebooks\04.K近邻算法.ipynb'
Move-Tracked 'notebooks\03_LogisticRegression\03_逻辑回归.ipynb'       'notebooks\05.逻辑回归.ipynb'
Move-Tracked 'notebooks\11_final_assignment\05_final_assignment.ipynb' 'notebooks\06.贷款违约预测.ipynb'

# ------------------------------------------------------------------ 4. 笔记迁入 docs/01

Write-Log "`n== 4/8 笔记迁入 docs/01（保持扁平，续编 11—21） ==" 'White'
Move-Tracked 'notebooks\01_LinearRegression\01_认识线性回归.md'        'docs\01-机器学习基础\11_线性回归.md'
Move-Tracked 'notebooks\03_LogisticRegression\01_认识逻辑回归.md'      'docs\01-机器学习基础\12_逻辑回归.md'
Move-Tracked 'notebooks\03_LogisticRegression\02_Sigmoid函数.md'      'docs\01-机器学习基础\13_Sigmoid函数.md'
Move-Tracked 'notebooks\03_LogisticRegression\03_逻辑回归求解.md'       'docs\01-机器学习基础\14_逻辑回归求解.md'
Move-Tracked 'notebooks\02_K-NearestNeighbor\02_KNN算法.md'           'docs\01-机器学习基础\15_KNN算法.md'
Move-Tracked 'notebooks\02_K-NearestNeighbor\assets\证明：p→∞时，闵氏距离就是切比雪夫距离。.md' 'docs\01-机器学习基础\16_闵可夫斯基距离与切比雪夫距离.md'
Move-Tracked 'notebooks\02_K-NearestNeighbor\assets\利用KNN算法对鸢尾花分类.md' 'docs\01-机器学习基础\17_KNN鸢尾花案例.md'
Move-Tracked 'notebooks\00_basics\assets\模型拟合.md'                  'docs\01-机器学习基础\18_模型拟合.md'
Move-Tracked 'notebooks\00_basics\assets\数据.md'                      'docs\01-机器学习基础\19_数据.md'
Move-Tracked 'notebooks\00_basics\assets\算法.md'                      'docs\01-机器学习基础\20_算法.md'
Move-Tracked 'notebooks\00_basics\assets\特征工程的步骤.md'             'docs\01-机器学习基础\21_特征工程的步骤.md'

# ------------------------------------------------------------------ 5. 图片统一改名

Write-Log "`n== 5/8 17 张图片 -> data/images/<topic>_figNN.png ==" 'White'
$images = @(
    @{ Src = 'notebooks\00_basics\assets\image.png';                                            Dst = 'data\images\ml_overview_fig01.png' },
    @{ Src = 'notebooks\00_basics\assets\image 1.png';                                          Dst = 'data\images\ml_overview_fig02.png' },
    @{ Src = 'notebooks\00_basics\assets\image 2.png';                                          Dst = 'data\images\ml_overview_fig03.png' },
    @{ Src = 'notebooks\00_basics\assets\image 3.png';                                          Dst = 'data\images\ml_overview_fig04.png' },
    @{ Src = 'notebooks\00_basics\assets\模型拟合\image.png';                                     Dst = 'data\images\model_fit_fig01.png' },
    @{ Src = 'notebooks\00_basics\assets\模型拟合\image 1.png';                                   Dst = 'data\images\model_fit_fig02.png' },
    @{ Src = 'notebooks\00_basics\assets\模型拟合\image 2.png';                                   Dst = 'data\images\model_fit_fig03.png' },
    @{ Src = 'notebooks\00_basics\assets\数据\image.png';                                        Dst = 'data\images\data_fig01.png' },
    @{ Src = 'notebooks\01_LinearRegression\assets\Demo_Linear_Regression.png';                  Dst = 'data\images\linear_regression_fig01.png' },
    @{ Src = 'notebooks\02_K-NearestNeighbor\assets\image.png';                                  Dst = 'data\images\knn_fig01.png' },
    @{ Src = 'notebooks\02_K-NearestNeighbor\assets\image 1.png';                                Dst = 'data\images\knn_fig02.png' },
    @{ Src = 'notebooks\02_K-NearestNeighbor\assets\image 2.png';                                Dst = 'data\images\knn_fig03.png' },
    @{ Src = 'notebooks\02_K-NearestNeighbor\assets\image 3.png';                                Dst = 'data\images\knn_fig04.png' },
    @{ Src = 'notebooks\02_K-NearestNeighbor\assets\image 4.png';                                Dst = 'data\images\knn_fig05.png' },
    @{ Src = 'notebooks\02_K-NearestNeighbor\assets\利用KNN算法对鸢尾花分类\image.png';            Dst = 'data\images\iris_fig01.png' },
    @{ Src = 'notebooks\02_K-NearestNeighbor\assets\利用KNN算法对鸢尾花分类\image 1.png';          Dst = 'data\images\iris_fig02.png' },
    @{ Src = 'notebooks\03_LogisticRegression\assets\sigmoid.png';                               Dst = 'data\images\sigmoid_fig01.png' }
)
foreach ($img in $images) { Move-Tracked $img.Src $img.Dst }

# ------------------------------------------------------------------ 6. 路径改写

Write-Log "`n== 6/8 改写数据与图片相对路径 ==" 'White'
Set-Replacements 'notebooks\02.简单线性回归.ipynb' @(
    @{ Old = './data/population_benefit_data.csv'; New = '../data/population_benefit_data.csv' }
)
Set-Replacements 'notebooks\03.多元线性回归.ipynb' @(
    @{ Old = './data/housing_price.csv'; New = '../data/housing_price.csv' }
)
Set-Replacements 'notebooks\05.逻辑回归.ipynb' @(
    @{ Old = './data/examination_admitted_data.csv'; New = '../data/examination_admitted_data.csv' }
)
Set-Replacements 'notebooks\04.K近邻算法.ipynb' @(
    @{ Old = "'data/手写数字识别.csv'"; New = "'../data/handwritten_digits.csv'" }
    @{ Old = 'assets/image.png';       New = '../data/images/knn_fig01.png' }
    @{ Old = 'assets/image%201.png';   New = '../data/images/knn_fig02.png' }
    @{ Old = 'assets/image%202.png';   New = '../data/images/knn_fig03.png' }
    @{ Old = 'assets/image%203.png';   New = '../data/images/knn_fig04.png' }
    @{ Old = 'assets/image%204.png';   New = '../data/images/knn_fig05.png' }
)
Set-Replacements 'notebooks\01.机器学习概述.ipynb' @(
    @{ Old = 'assets/image.png';     New = '../data/images/ml_overview_fig01.png' }
    @{ Old = 'assets/image%201.png'; New = '../data/images/ml_overview_fig02.png' }
    @{ Old = 'assets/image%202.png'; New = '../data/images/ml_overview_fig03.png' }
    @{ Old = 'assets/image%203.png'; New = '../data/images/ml_overview_fig04.png' }
)
Set-Replacements 'notebooks\06.贷款违约预测.ipynb' @(
    @{ Old = "'loan_train.csv'"; New = "'../data/loan_train.csv'" }
    @{ Old = "'loan_test.csv'";  New = "'../data/loan_test.csv'" }
)
Set-Replacements 'docs\01-机器学习基础\11_线性回归.md' @(
    @{ Old = './assets/Demo_Linear_Regression.png'; New = '../../data/images/linear_regression_fig01.png' }
)
Set-Replacements 'docs\01-机器学习基础\15_KNN算法.md' @(
    @{ Old = 'assets/image.png';     New = '../../data/images/knn_fig01.png' }
    @{ Old = 'assets/image%201.png'; New = '../../data/images/knn_fig02.png' }
    @{ Old = 'assets/image%202.png'; New = '../../data/images/knn_fig03.png' }
    @{ Old = 'assets/image%203.png'; New = '../../data/images/knn_fig04.png' }
    @{ Old = 'assets/image%204.png'; New = '../../data/images/knn_fig05.png' }
)
Set-Replacements 'docs\01-机器学习基础\13_Sigmoid函数.md' @(
    @{ Old = './assets/sigmoid.png'; New = '../../data/images/sigmoid_fig01.png' }
)
Set-Replacements 'docs\01-机器学习基础\17_KNN鸢尾花案例.md' @(
    @{ Old = '利用KNN算法对鸢尾花分类/image.png';     New = '../../data/images/iris_fig01.png' }
    @{ Old = '利用KNN算法对鸢尾花分类/image%201.png'; New = '../../data/images/iris_fig02.png' }
)
Set-Replacements 'docs\01-机器学习基础\18_模型拟合.md' @(
    @{ Old = '模型拟合/image.png';     New = '../../data/images/model_fit_fig01.png' }
    @{ Old = '模型拟合/image%201.png'; New = '../../data/images/model_fit_fig02.png' }
    @{ Old = '模型拟合/image%202.png'; New = '../../data/images/model_fit_fig03.png' }
)
Set-Replacements 'docs\01-机器学习基础\19_数据.md' @(
    @{ Old = '数据/image.png'; New = '../../data/images/data_fig01.png' }
)

if ($ExportAttachments) {
    Write-Log "`n== 6b/8 导出 attachment 图片 ==" 'White'
    $nbRel = 'notebooks\00.机器学习课程笔记.ipynb'
    $nbPath = Join-Path $RepoRoot $nbRel
    if (Test-Path -LiteralPath $nbPath) {
        $raw = [IO.File]::ReadAllText($nbPath, [Text.Encoding]::UTF8)
        $json = $raw | ConvertFrom-Json
        $map = @{}
        $i = 0
        foreach ($cell in $json.cells) {
            if ($null -eq $cell.attachments) { continue }
            foreach ($prop in $cell.attachments.PSObject.Properties) {
                $i++
                $mime = $prop.Value.PSObject.Properties.Name | Select-Object -First 1
                $b64 = $prop.Value.$mime
                $name = "course_notes_fig{0:D2}.png" -f $i
                $target = Join-Path $RepoRoot "data\images\$name"
                Invoke-Op "导出 $($prop.Name) -> data/images/$name" {
                    $dir = Split-Path -Parent $target
                    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
                    [IO.File]::WriteAllBytes($target, [Convert]::FromBase64String($b64))
                }
                $map[$prop.Name] = "../data/images/$name"
            }
        }
        foreach ($key in $map.Keys) {
            Set-Replacements $nbRel @(@{ Old = "attachment:$key"; New = $map[$key] })
        }
    }
}

# ------------------------------------------------------------------ 7. 清理空目录

Write-Log "`n== 7/8 清理空目录与旧壳 ==" 'White'
$dirs = @(
    'notebooks\00_basics', 'notebooks\01_LinearRegression', 'notebooks\02_K-NearestNeighbor',
    'notebooks\03_LogisticRegression', 'notebooks\04_Clustering', 'notebooks\05_DecisionTree',
    'notebooks\06_SupportVectorMachine', 'notebooks\11_final_assignment'
)
foreach ($d in $dirs) {
    $full = Join-Path $RepoRoot $d
    if (-not (Test-Path -LiteralPath $full)) { continue }
    $left = Get-ChildItem -LiteralPath $full -Recurse -File -Force
    if ($left.Count -gt 0) {
        if (-not $Execute) {
            Write-Log "  · dry-run：$d 待迁移的 $($left.Count) 个文件移走后删除" 'DarkGray'
            continue
        }
        Write-Log "  ! $d 仍有 $($left.Count) 个文件，未删除：$(($left | Select-Object -First 3 | ForEach-Object { $_.Name }) -join ', ')" 'Red'
        $script:failed++
        continue
    }
    Invoke-Op "Remove-Item `"$d`" -Recurse" { Remove-Item -LiteralPath $full -Recurse -Force }
}

# ------------------------------------------------------------------ 8. 断链校验

if (-not $SkipLinkCheck) {
    Write-Log "`n== 8/8 断链校验 ==" 'White'
    $bad = New-Object System.Collections.Generic.List[string]
    $roots = @((Join-Path $RepoRoot 'notebooks'), (Join-Path $RepoRoot 'docs'))
    $files = foreach ($root in $roots) {
        if (Test-Path -LiteralPath $root) {
            Get-ChildItem -LiteralPath $root -Recurse -File -Force |
                Where-Object { $_.Extension -in '.ipynb', '.md' }
        }
    }
    foreach ($file in $files) {
        $text = [IO.File]::ReadAllText($file.FullName, [Text.Encoding]::UTF8)
        foreach ($m in [regex]::Matches($text, '!\[[^\]]*\]\(([^)]+)\)')) {
            $ref = $m.Groups[1].Value.Trim()
            if ($ref -match '^(https?:|data:|#)') { continue }
            if ($ref -like 'attachment:*') { $bad.Add("$($file.FullName)  attachment 未导出：$ref"); continue }
            $decoded = [Uri]::UnescapeDataString($ref.Split('#')[0])
            try {
                $target = [IO.Path]::GetFullPath((Join-Path $file.DirectoryName $decoded))
            }
            catch {
                Write-Log "  · 无法解析的图片引用（跳过）：$ref" 'DarkYellow'
                continue
            }
            if (-not (Test-Path -LiteralPath $target)) { $bad.Add("$($file.FullName)  图片不存在：$ref") }
        }
        foreach ($m in [regex]::Matches($text, "read_(?:csv|excel|table)\(\s*['`"]([^'`"]+)['`"]")) {
            $ref = $m.Groups[1].Value
            if ($ref -match '^(https?:|[A-Za-z]:)') { continue }
            try {
                $target = [IO.Path]::GetFullPath((Join-Path $file.DirectoryName $ref))
            }
            catch {
                Write-Log "  · 无法解析的数据引用（跳过）：$ref" 'DarkYellow'
                continue
            }
            if (-not (Test-Path -LiteralPath $target)) {
                $rel = $target.Replace($RepoRoot + '\', '')
                if ($rel -like 'data\loan_*' -or $rel -like 'data\handwritten_*') {
                    Write-Log "  · 已知缺失（待补）：$rel" 'DarkYellow'
                }
                else { $bad.Add("$($file.FullName)  数据不存在：$ref") }
            }
        }
    }
    if ($bad.Count -eq 0) {
        Write-Log '  断链校验通过。' 'Green'
    }
    else {
        Write-Log "  发现 $($bad.Count) 处断链：" 'Red'
        $bad | ForEach-Object { Write-Log "    - $_" 'Red' }
        if ($Execute) { $script:failed += $bad.Count }
        else { Write-Log '  · dry-run：上述断链在 -Execute 后按计划修复，不计入失败。' 'DarkYellow' }
    }
}

# ------------------------------------------------------------------ 汇总

Write-Log ("`n" + ('-' * 72)) 'White'
Write-Log ("汇总：计划/执行 {0} 项，跳过 {1} 项，问题 {2} 项" -f $script:planned, $script:skipped, $script:failed) 'White'
if (-not $Execute) {
    Write-Log '当前为 dry-run，未改动任何文件。确认后执行：' 'Yellow'
    Write-Log '  powershell -ExecutionPolicy Bypass -File scripts\migrate_flat_notebooks.ps1 -Execute' 'Yellow'
}
else {
    Write-Log "操作日志：$logPath" 'White'
    Write-Log '下一步：' 'White'
    Write-Log '  1) 新建 notebooks/README.md、notebooks/STYLE.md、data/README.md、docs/README.md、docs/01-机器学习基础/README.md'
    Write-Log '  2) python scripts/check_project.py --update-baseline'
    Write-Log '  3) python scripts/build_index.py'
}
if ($script:failed -gt 0) { exit 1 }
exit 0

#!/bin/bash
# SessionStart hook — injects project context into Claude's session

CWD=$(pwd)
TODAY=$(date '+%Y-%m-%d')

PROJECT_TYPE="generic"
PROJECT_NAME=$(basename "$CWD")

if [ -f "package.json" ]; then
  PROJECT_NAME=$(jq -r '.name // empty' package.json 2>/dev/null || echo "$PROJECT_NAME")
  if jq -e '.dependencies.react // .devDependencies.react' package.json &>/dev/null; then
    PROJECT_TYPE="React"
  else
    PROJECT_TYPE="Node.js"
  fi
elif [ -f "pom.xml" ]; then
  PROJECT_TYPE="Java/Maven"
  PROJECT_NAME=$(grep -m1 '<artifactId>' pom.xml | sed 's/.*<artifactId>\(.*\)<\/artifactId>.*/\1/' | xargs)
elif [ -f "build.gradle" ] || [ -f "build.gradle.kts" ]; then
  PROJECT_TYPE="Java/Gradle"
elif [ -f "Package.swift" ]; then
  PROJECT_TYPE="Swift"
  PROJECT_NAME=$(grep -m1 'name:' Package.swift | sed 's/.*name:[[:space:]]*"\(.*\)".*/\1/' | xargs)
elif [ -f "composer.json" ]; then
  PROJECT_TYPE="PHP"
  PROJECT_NAME=$(jq -r '.name // empty' composer.json 2>/dev/null || echo "$PROJECT_NAME")
fi

echo "PROJECT: ${PROJECT_NAME}"
echo "TYPE: ${PROJECT_TYPE}"
echo "DIR: ${CWD}"
echo "DATE: ${TODAY}"

GIT_BRANCH=$(git branch --show-current 2>/dev/null)
if [ -n "$GIT_BRANCH" ]; then
  MODIFIED=$(git status --porcelain 2>/dev/null | grep -c '^ M\|^M\|^MM' || echo 0)
  UNTRACKED=$(git status --porcelain 2>/dev/null | grep -c '^??' || echo 0)
  STAGED=$(git status --porcelain 2>/dev/null | grep -c '^[MADRC]' || echo 0)
  AHEAD=$(git rev-list --count "@{u}..HEAD" 2>/dev/null || echo 0)

  echo "GIT_BRANCH: ${GIT_BRANCH}"
  echo "GIT_MODIFIED: ${MODIFIED}"
  echo "GIT_UNTRACKED: ${UNTRACKED}"
  echo "GIT_STAGED: ${STAGED}"
  [ "$AHEAD" -gt 0 ] && echo "GIT_AHEAD: ${AHEAD}"

  RECENT=$(git log --oneline -3 2>/dev/null | tr '\n' '|')
  [ -n "$RECENT" ] && echo "GIT_RECENT: ${RECENT}"

  if echo "$GIT_BRANCH" | grep -qiE '^main$|^master$|^production$|^prod$'; then
    echo "WARNING: on protected branch '${GIT_BRANCH}' — confirm destructive ops before executing"
  fi
fi

TODO_COUNT=$(grep -rn "TODO\|FIXME\|HACK" \
  --include="*.ts" --include="*.tsx" --include="*.js" \
  --include="*.java" --include="*.swift" --include="*.php" \
  . 2>/dev/null \
  | grep -v "node_modules\|vendor\|target\|build\|dist\|\.claude" \
  | wc -l | xargs)

[ "$TODO_COUNT" -gt 0 ] && echo "TODO_COUNT: ${TODO_COUNT}"

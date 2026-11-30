import type { Plugin as V1Plugin } from "@opencode-ai/plugin";
import type { Plugin } from "@opencode/plugin";
import { readdirSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const current_dir = dirname(fileURLToPath(import.meta.url));
const skills_dir = join(current_dir, "skills");
const install_rules = join(skills_dir, "brightdata-cli", "rules", "install.md");

// Bright Data settings that shell commands (the `bdata` CLI and skill scripts) read.
const ENV_KEYS = [
  "BRIGHTDATA_API_KEY",
  "BRIGHTDATA_UNLOCKER_ZONE",
  "BRIGHTDATA_SERP_ZONE",
  "BRIGHTDATA_POLLING_TIMEOUT",
] as const;

function forwardEnv(env: Record<string, string | undefined>) {
  for (const key of ENV_KEYS) {
    if (process.env[key]) env[key] = process.env[key];
  }
}

// Minimal SKILL.md frontmatter reader: `key: value`, quoted values, and `|` / `>` block scalars.
function readSkill(file: string) {
  const raw = readFileSync(file, "utf8").replace(/\r\n/g, "\n");
  const match = raw.match(/^---\n([\s\S]*?)\n---\n?/);
  const fields: Record<string, string> = {};
  if (match) {
    const lines = match[1].split("\n");
    for (let i = 0; i < lines.length; i++) {
      const kv = lines[i].match(/^([A-Za-z][\w-]*):\s*(.*)$/);
      if (!kv) continue;
      let value = kv[2].trim();
      if (/^[|>][-+]?$/.test(value)) {
        const block: string[] = [];
        while (i + 1 < lines.length && (lines[i + 1].trim() === "" || /^\s/.test(lines[i + 1]))) {
          block.push(lines[++i].trim());
        }
        value = value.startsWith(">") ? block.join(" ").replace(/\s+/g, " ").trim() : block.join("\n").trim();
      } else if (/^".*"$/.test(value)) {
        try {
          value = JSON.parse(value);
        } catch {
          value = value.slice(1, -1);
        }
      } else if (/^'.*'$/.test(value)) {
        value = value.slice(1, -1).replace(/''/g, "'");
      }
      fields[kv[1]] = value;
    }
  }
  return { fields, content: match ? raw.slice(match[0].length) : raw };
}

function loadSkills() {
  const skills = [];
  for (const entry of readdirSync(skills_dir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const path = join(skills_dir, entry.name, "SKILL.md");
    try {
      const { fields, content } = readSkill(path);
      const name = fields.name || entry.name;
      skills.push({ id: name, name, description: fields.description, path, content });
    } catch {
      // Skip folders without a readable SKILL.md.
    }
  }
  return skills;
}

// OpenCode 1.x entrypoint: returns V1 hooks.
const server: V1Plugin = async () => {
  return {
    async config(input) {
      input.instructions ??= [];
      // @ts-expect-error -- skills is a new opencode feature, types not yet updated
      input.skills ??= {};
      // @ts-expect-error -- skills is a new opencode feature, types not yet updated
      input.skills.paths ??= [];

      input.instructions.push(install_rules);

      // @ts-expect-error -- skills is a new opencode feature, types not yet updated
      input.skills.paths.push(skills_dir);
    },

    "shell.env": async (_input, output) => {
      forwardEnv(output.env);
    },
  };
};

// OpenCode 2.x entrypoint: registers skills, instructions, and shell env through the plugin context.
const v2 = {
  id: "brightdata",
  async setup(ctx) {
    const skills = loadSkills();
    const install = readFileSync(install_rules, "utf8");

    await ctx.skill.transform((editor) => {
      for (const skill of skills) {
        // A skill the user installed with the same id takes precedence.
        if (editor.get(skill.id)) continue;
        editor.add(skill as Parameters<typeof editor.add>[0]);
      }
    });

    await ctx.session.hook("context", (event) => {
      event.system.push({ type: "text", text: install });
    });

    await ctx.shell.hook("create.before", (event) => {
      forwardEnv(event.env);
    });
  },
} satisfies Parameters<typeof Plugin.define>[0];

// One default export serves both: OpenCode 1.x calls `server()`, OpenCode 2.x reads `id` and `setup()`.
export default { ...v2, server };

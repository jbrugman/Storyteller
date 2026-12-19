@import nl.llm.storyteller.api.web.StoryContextPage
@import nl.llm.storyteller.api.web.StorySettingsPage

@param StorySettingsPage page
@param String appVersion = "unknown"
@param StoryContextPage context
@param boolean streamingEnabled = false
@param boolean validationEnabled = true
@param boolean graphEnabled = true
@param String maxTokens = ""
@param int defaultMaxTokens = 0
@param String model = ""
@param String effectiveModel = ""
@param String validationModel = ""
@param String effectiveValidationModel = ""
@param String memoryModel = ""
@param String effectiveMemoryModel = ""

<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Story settings</title>
    <script src="/story-theme.js"></script>
    <link rel="stylesheet" href="/storyteller.css">
  </head>
  <body>
    <main class="settings-page">
      <header class="story-header">
        <div>
          <p class="eyebrow">Storyteller ${appVersion}</p>
          <h1>Story settings</h1>
        </div>
        <a class="header-action" href="/story">Back to story</a>
      </header>

      <section class="panel theme-settings" aria-label="Appearance">
        <label for="theme">Theme</label>
        <select id="theme">
          <option value="default">Default</option>
          <option value="dark-sci-fi">Ski-fi</option>
          <option value="nature">Nature</option>
          <option value="ocean">Ocean</option>
          <option value="passion">Passion</option>
          <option value="summer">Summer</option>
          <option value="evening">Evening</option>
        </select>
        <p class="setting-hint">Applies immediately and is remembered in this browser for one year when cookies are enabled.</p>
      </section>

      <form method="post" action="/story/settings" class="panel settings-form">
        <p class="intro">
          These prompts belong to this session and are used for subsequent story turns and validation.
        </p>

        <label for="systemPrompt">System prompt</label>
        <textarea id="systemPrompt" name="systemPrompt" rows="12" maxlength="1000000"
                  required>${page.prompts().systemPrompt()}</textarea>

        <label for="fixedProtagonists">Fixed protagonists (YAML)</label>
        @if(page.hasYamlError())
          <p id="fixed-protagonists-error" class="settings-error" role="alert"
             data-line="${page.yamlErrorLine()}" data-column="${page.yamlErrorColumn()}">
            Invalid YAML at line ${page.yamlErrorLine()}, column ${page.yamlErrorColumn()}: ${page.yamlError()}
          </p>
        @endif
        <textarea id="fixedProtagonists" name="fixedProtagonists" rows="12" maxlength="1000000"
                  aria-invalid="${page.hasYamlError()}"
                  aria-describedby="${page.hasYamlError() ? "fixed-protagonists-error" : null}"
                  required>${page.prompts().fixedProtagonists()}</textarea>

        <label for="rules">Rules</label>
        <textarea id="rules" name="rules" rows="12" maxlength="1000000"
                  required>${page.prompts().rules()}</textarea>

        <label for="knowledgeGraph">Knowledge graph (JSON)</label>
        @if(page.hasKnowledgeGraphError())
          <p id="knowledge-graph-error" class="settings-error" role="alert">
            ${page.knowledgeGraphError()}
          </p>
        @endif
        <textarea id="knowledgeGraph" name="knowledgeGraph" rows="18" maxlength="1000000"
                  aria-invalid="${page.hasKnowledgeGraphError()}"
                  aria-describedby="${page.hasKnowledgeGraphError() ? "knowledge-graph-error" : null}"
                  required>${page.knowledgeGraph()}</textarea>

        <fieldset>
          <legend>Knowledge graph</legend>
          <label><input type="checkbox" id="graphEnabled" name="graphEnabled" checked="${graphEnabled}"> Use the knowledge graph</label>
          <p class="setting-hint">When on, facts from the graph above ground story generation and validation, and each turn
            updates the graph automatically. The graph tools below always stay available. When off, the story ignores the
            graph and stops updating it; stored facts are kept. Defaults to the server's graph.enabled setting and is saved
            per session in the database.</p>
          <div class="graph-tools" aria-label="Knowledge graph actions">
            <span>Graph tools</span>
            <button class="compact-button" type="submit"
                    formaction="/story/settings/graph/generate-empty"
                    data-graph-action="generate">Generate empty</button>
            <button class="compact-button" type="submit"
                    formaction="/story/settings/graph/fill-fixed-protagonists"
                    data-graph-action="fill">Fill from protagonists</button>
            <button class="compact-button danger-button" type="submit"
                    formaction="/story/settings/graph/reset-turn-based"
                    data-graph-action="reset">Reset turn-based</button>
          </div>
        </fieldset>

        <fieldset class="model-fieldset">
          <legend>Models</legend>
          <input type="hidden" name="modelSettings" value="true">
          <label for="model">Story model (chat)</label>
          <div class="model-picker">
            <select id="model" name="model">
              <option value="" selected="${model.isEmpty()}">Use server default</option>
              @if(!model.isEmpty())
                <option value="${model}" selected>${model} (saved override)</option>
              @endif
            </select>
            <button type="button" class="model-fetch-button" id="fetchModels">Fetch models</button>
          </div>
          <label for="validationModel">Validation model</label>
          <div class="model-picker">
            <select id="validationModel" name="validationModel">
              <option value="" selected="${validationModel.isEmpty()}">Use server default</option>
              @if(!validationModel.isEmpty())
                <option value="${validationModel}" selected>${validationModel} (saved override)</option>
              @endif
            </select>
          </div>
          <label for="memoryModel">Memory model</label>
          <div class="model-picker">
            <select id="memoryModel" name="memoryModel">
              <option value="" selected="${memoryModel.isEmpty()}">Use server default</option>
              @if(!memoryModel.isEmpty())
                <option value="${memoryModel}" selected>${memoryModel} (saved override)</option>
              @endif
            </select>
          </div>
          <p class="setting-hint">
            Server defaults: chat=@if(effectiveModel.isEmpty())backend loaded model@else${effectiveModel}@endif,
            validation=@if(effectiveValidationModel.isEmpty())backend loaded model@else${effectiveValidationModel}@endif,
            memory=@if(effectiveMemoryModel.isEmpty())backend loaded model@else${effectiveMemoryModel}@endif.
            Until you choose a model here, each session uses its configured server default. A chosen model is saved per
            session in the database and overrides the configuration for subsequent requests.
          </p>
          <p id="model-status" class="setting-hint" role="status">No models fetched yet.</p>
        </fieldset>

        <fieldset>
          <legend>Response generation</legend>
          <input type="hidden" name="generationSettings" value="true">
          <label><input type="checkbox" id="streamingEnabled" name="streamingEnabled" checked="${streamingEnabled}"> Streaming</label>
          <label><input type="checkbox" id="validationEnabled" name="validationEnabled" checked="${validationEnabled}"> Validation</label>
          <p class="setting-hint">Streaming shows text while it is generated and requires validation to be off. Enabling either option turns the other off. Both may be off. Saved per session in the database.</p>
        </fieldset>

        <fieldset class="temperature-fieldset">
          <label for="temperature">Chat temperature</label>
          <p class="setting-hint">
            Controls randomness in the story. Lower values are more deterministic, higher values are more creative.
            Range: 0 (exact) to 2 (maximally diverse).
          </p>
          <div class="temperature-control">
            @if(page.temperature() != null)
              <input type="range" id="temperature" name="temperature" min="0" max="2" step="0.01"
                     value="${page.temperature()}" />
            @else
              <input type="range" id="temperature" name="temperature" min="0" max="2" step="0.01" />
            @endif
            <output id="temperatureValue" for="temperature">
              @if(page.temperature() != null)
                ${String.format("%.2f", page.temperature())}
              @else
                default
              @endif
            </output>
          </div>
        </fieldset>

        <fieldset class="max-tokens-fieldset">
          <label for="maxTokens">Maximum response tokens</label>
          <p class="setting-hint">
            Limits how many tokens one response may use. Leave the field empty to follow the server default shown as
            placeholder, or enter 0 for no limit. Only a limit can stop a response mid-sentence, so lower it
            deliberately on a smaller model. Range: 0 to 1000000. Saved per session in the database.
          </p>
          <input type="number" id="maxTokens" name="maxTokens" min="0" max="1000000" step="1"
                 value="${maxTokens}" placeholder="${defaultMaxTokens}" />
        </fieldset>

        <fieldset class="context-fieldset">
          <legend>Context window</legend>
          <input type="hidden" name="contextSettings" value="true">
          <label for="contextMode">Recent story sent verbatim</label>
          <select id="contextMode" name="contextMode">
            <option value="turns" selected="${context.isMode("turns")}">Turns (default)</option>
            <option value="rolling" selected="${context.isMode("rolling")}">Rolling window</option>
          </select>
          <p class="setting-hint">
            Turns sends the configured number of recent turns. Rolling fills the model's context window with as many
            recent turns as still fit: the prompts, canonical state, summaries and this turn always go out, and the
            older story reaches the model through its summaries. A session that chooses rolling has to name its size
            below. Saved per session in the database.
          </p>
          <label for="contextWindow">Model context window (tokens)</label>
          @if(page.hasContextError())
            <p id="context-error" class="settings-error" role="alert">
              ${page.contextError()}
            </p>
          @endif
          <input type="number" id="contextWindow" name="contextWindow"
                 min="${context.needsWindow() ? 1 : 0}" max="100000000" step="1"
                 value="${context.displayedWindow()}" placeholder="${context.serverWindow()}"
                 disabled="${!context.usesRolling()}"
                 required="${context.needsWindow()}"
                 aria-invalid="${page.hasContextError()}"
                 aria-describedby="${page.hasContextError() ? "context-error" : null}" />
          <p class="setting-hint">
            Rolling plans the story against this size, so a session on rolling has to name one;
            ${context.recommendedWindow()} is a workable start for a smaller local model, and a model that reserves room
            for its reasoning counts that room in the size too. Turns mode ignores the size, so the field is only
            editable for rolling and a stored size is kept for when rolling comes back. An empty field follows the
            server size shown as placeholder. Range: 0 to 100000000. Saved per session in the database.
          </p>
        </fieldset>

        <div class="settings-actions">
          <button type="submit">Save settings</button>
        </div>
      </form>
    </main>
    @if(page.hasNotification())
      <div id="settings-notification" class="notification-modal" role="alertdialog" aria-modal="true"
           aria-labelledby="settings-notification-title"
           aria-describedby="settings-notification-message">
        <div class="notification-modal-content">
          <p id="settings-notification-title" class="notification-modal-title">${page.notificationTitle()}</p>
          <p id="settings-notification-message">${page.notificationMessage()}</p>
          <button id="settings-notification-close" type="button">Close</button>
        </div>
      </div>
    @endif
    @if(page.hasYamlError())
      <script>
        const yamlEditor = document.getElementById("fixedProtagonists");
        const yamlError = document.getElementById("fixed-protagonists-error");
        const targetLine = Number(yamlError.dataset.line);
        const targetColumn = Number(yamlError.dataset.column);
        const lines = yamlEditor.value.split("\n");
        let offset = 0;
        for (let line = 1; line < targetLine && line <= lines.length; line += 1) {
          offset += lines[line - 1].length + 1;
        }
        const position = Math.min(offset + Math.max(0, targetColumn - 1), yamlEditor.value.length);
        yamlEditor.focus();
        yamlEditor.setSelectionRange(position, Math.min(position + 1, yamlEditor.value.length));
      </script>
    @endif
    <script>
      const settingsNotification = document.getElementById("settings-notification");
      const settingsNotificationClose = document.getElementById("settings-notification-close");
      const closeSettingsNotification = () => {
        if (settingsNotification) {
          settingsNotification.hidden = true;
          window.history.replaceState({}, "", "/story/settings");
        }
      };
      settingsNotificationClose?.addEventListener("click", closeSettingsNotification);
      if (settingsNotification) {
        window.setTimeout(closeSettingsNotification, 8000);
      }
      const settingsForm = document.querySelector(".settings-form");
      const knowledgeGraphEditor = document.getElementById("knowledgeGraph");
      const graphHasData = () => {
        try {
          const graph = JSON.parse(knowledgeGraphEditor.value);
          return Object.keys(graph.entities || {}).length > 0 || (graph.facts || []).length > 0;
        } catch (_) {
          return true;
        }
      };
      settingsForm.addEventListener("submit", event => {
        const action = event.submitter?.dataset.graphAction;
        let warning = "";
        if (action === "reset" && graphHasData()) {
          warning = "Remove all turn-based facts and entities? Fixed and manual graph data will be kept.";
        } else if (action === "fill" && graphHasData()) {
          warning = "The knowledge graph already contains data. Replace it with facts generated from Fixed protagonists?";
        } else if (action === "generate" && graphHasData()) {
          warning = "The knowledge graph already contains data. Replace it with a minimal empty graph?";
        }
        if (warning && !window.confirm(warning)) {
          event.preventDefault();
          return;
        }
        if (event.submitter) {
          event.submitter.disabled = true;
        }
      });
    </script>
    <script>
      const streaming = document.getElementById("streamingEnabled");
      const validation = document.getElementById("validationEnabled");
      streaming.addEventListener("change", () => { if (streaming.checked) validation.checked = false; });
      validation.addEventListener("change", () => { if (validation.checked) streaming.checked = false; });
      const contextMode = document.getElementById("contextMode");
      const contextWindow = document.getElementById("contextWindow");
      const serverWindow = ${context.serverWindow()};
      const recommendedWindow = ${context.recommendedWindow()};
      // Only rolling reads the size, so turns mode grays the field out instead of inviting an edit that does nothing.
      const applyContextState = () => {
        const rolling = contextMode.value === "rolling";
        const named = Number(contextWindow.value.trim() || 0) > 0;
        contextWindow.disabled = !rolling;
        contextWindow.required = rolling && !named && serverWindow <= 0;
        contextWindow.min = rolling && !named && serverWindow <= 0 ? "1" : "0";
      };
      contextMode.addEventListener("change", () => {
        if (contextMode.value === "rolling" && Number(contextWindow.value.trim() || 0) <= 0 && serverWindow <= 0) {
          contextWindow.value = recommendedWindow;
        }
        applyContextState();
      });
      const temperatureSlider = document.getElementById("temperature");
      const temperatureValue = document.getElementById("temperatureValue");
      if (temperatureSlider) {
        temperatureSlider.addEventListener("input", () => {
          const val = parseFloat(temperatureSlider.value);
          temperatureValue.textContent = isNaN(val) ? "default" : val.toFixed(2);
        });
      }
      const modelSelects = ["model", "validationModel", "memoryModel"]
        .map(id => document.getElementById(id)).filter(select => select !== null);
      const fetchModels = document.getElementById("fetchModels");
      const modelStatus = document.getElementById("model-status");
      fetchModels?.addEventListener("click", async () => {
        fetchModels.disabled = true;
        modelStatus.textContent = "Fetching models…";
        try {
          const response = await fetch("/v1/models", { credentials: "include" });
          const payload = await response.json().catch(() => null);
          if (!response.ok) {
            throw new Error(payload?.message || "Could not fetch models from the server.");
          }
          const models = Array.isArray(payload) ? payload : [];
          modelSelects.forEach(modelSelect => {
            const current = modelSelect.value;
            for (const option of Array.from(modelSelect.options)) {
              if (option.dataset.fetched === "true") option.remove();
            }
            for (const entry of models) {
              if (!entry || typeof entry.id !== "string" || !entry.id) continue;
              if (Array.from(modelSelect.options).some(option => option.value === entry.id)) continue;
              const option = document.createElement("option");
              option.value = entry.id;
              option.dataset.fetched = "true";
              option.textContent = entry.label && entry.label !== entry.id
                ? entry.label + " (" + entry.id + ")" : entry.id;
              if (entry.contextWindow) option.textContent += " · " + entry.contextWindow + " tokens";
              modelSelect.append(option);
            }
            modelSelect.value = current;
          });
          modelStatus.textContent = models.length + " models fetched.";
        } catch (error) {
          modelStatus.textContent = error.message;
        } finally {
          fetchModels.disabled = false;
        }
      });
    </script>
  </body>
</html>

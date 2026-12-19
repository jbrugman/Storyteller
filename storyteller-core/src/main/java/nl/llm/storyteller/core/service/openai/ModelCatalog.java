package nl.llm.storyteller.core.service.openai;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import nl.llm.storyteller.core.JsonSupport;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

public final class ModelCatalog {
  private static final Duration LISTING_TIMEOUT = Duration.ofSeconds(20);
  private static final Set<String> CHAT_MODEL_TYPES = Set.of("llm", "vlm");

  private final URI modelsUri;
  private final String apiKey;
  private final HttpClient httpClient;

  public ModelCatalog(String chatCompletionsUrl, String apiKey) {
    this(OpenAiBackendIdentity.modelsUri(chatCompletionsUrl), apiKey, HttpClient.newHttpClient());
  }

  ModelCatalog(URI modelsUri, String apiKey, HttpClient httpClient) {
    this.modelsUri = modelsUri;
    this.apiKey = apiKey == null ? "" : apiKey;
    this.httpClient = httpClient;
  }

  public List<ModelInfo> list() throws IOException, InterruptedException {
    if (modelsUri.getScheme() == null || modelsUri.getHost() == null) {
      throw new IOException("No OpenAI-compatible endpoint is configured for model discovery.");
    }
    HttpRequest.Builder request = HttpRequest.newBuilder(modelsUri)
      .timeout(LISTING_TIMEOUT)
      .GET();
    if (!apiKey.isBlank()) {
      request.header("Authorization", "Bearer " + apiKey);
    }
    HttpResponse<String> response = httpClient.send(request.build(), HttpResponse.BodyHandlers.ofString());
    if (response.statusCode() < 200 || response.statusCode() >= 300) {
      throw new IOException("OpenAI-compatible models endpoint returned HTTP " + response.statusCode() + ".");
    }
    return parse(response.body());
  }

  static List<ModelInfo> parse(String body) throws IOException {
    JsonNode root;
    try {
      root = JsonSupport.OBJECT_MAPPER.readTree(body);
    } catch (JsonProcessingException ex) {
      throw new IOException("OpenAI-compatible models endpoint returned invalid JSON.", ex);
    }
    if (root == null) {
      throw new IOException("OpenAI-compatible models endpoint returned an empty response.");
    }
    JsonNode entries = root.isArray() ? root : root.path("data").isArray() ? root.path("data") : root.path("models");
    if (!entries.isArray()) {
      throw new IOException("OpenAI-compatible models endpoint did not return a model list.");
    }
    Map<String, ModelInfo> models = new LinkedHashMap<>();
    for (JsonNode entry : entries) {
      if (!entry.isObject()) {
        continue;
      }
      String id = entry.path("id").asText("").trim();
      if (id.isEmpty() || !isChatModel(entry)) {
        continue;
      }
      String name = entry.path("name").asText("").trim();
      models.putIfAbsent(id, new ModelInfo(id, name.isEmpty() ? null : name, contextWindow(entry)));
    }
    List<ModelInfo> result = new ArrayList<>(models.values());
    result.sort(Comparator.comparing(model -> model.id().toLowerCase(Locale.ROOT)));
    return List.copyOf(result);
  }

  private static boolean isChatModel(JsonNode entry) {
    String type = entry.path("model_type").asText("").trim().toLowerCase(Locale.ROOT);
    return type.isEmpty() || CHAT_MODEL_TYPES.contains(type);
  }

  private static Long contextWindow(JsonNode entry) {
    for (String field : List.of("context_length", "max_context_length", "max_model_len", "context_window")) {
      JsonNode value = entry.path(field);
      if (value.isNumber() && value.canConvertToLong() && value.longValue() > 0) {
        return value.longValue();
      }
      if (value.isTextual()) {
        try {
          long parsed = Long.parseLong(value.textValue().trim());
          if (parsed > 0) {
            return parsed;
          }
        } catch (NumberFormatException _) {
          // Try the next commonly used field name.
        }
      }
    }
    return null;
  }
}

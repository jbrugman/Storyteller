package nl.llm.storyteller.core.service;

import nl.llm.storyteller.core.model.Message;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public final class ValidationClient {
  private final ChatClient client;
  private final nl.llm.storyteller.core.config.AppConfig config;
  private volatile boolean automaticStructuredOutputRejected;

  public ValidationClient(ChatClient client, nl.llm.storyteller.core.config.AppConfig config) {
    this.client = client;
    this.config = config;
  }

  public String validate(String validationSystemPrompt, String validationRequest) throws IOException, InterruptedException {
    return validate(validationSystemPrompt, validationRequest, null);
  }

  public String validate(String validationSystemPrompt, String validationRequest, String model)
    throws IOException, InterruptedException {
    List<Message> messages = List.of(
      new Message("system", validationSystemPrompt),
      new Message("user", validationRequest)
    );

    Map<String, Object> options = validationOptions(model);
    try {
      return client.chat(messages, options, config.validationRequestTimeoutSeconds());
    } catch (StructuredOutputNotSupportedException ex) {
      if (!usesAutomaticStructuredOutput(options)) {
        throw ex;
      }
      automaticStructuredOutputRejected = true;
      return client.chat(messages, withModel(config.validationOptions(), model), config.validationRequestTimeoutSeconds());
    }
  }

  private Map<String, Object> validationOptions() {
    return validationOptions(null);
  }

  private Map<String, Object> validationOptions(String model) {
    if ("text".equalsIgnoreCase(config.validationOutputMode()) || automaticStructuredOutputRejected) {
      return withModel(config.validationOptions(), model);
    }

    Map<String, Object> options = new LinkedHashMap<>(config.validationOptions());
    options.put("response_format", ValidationDecisionSchema.responseFormat());
    return withModel(Map.copyOf(options), model);
  }

  private static Map<String, Object> withModel(Map<String, Object> options, String model) {
    if (model == null || model.isBlank()) {
      return options;
    }
    Map<String, Object> overridden = new LinkedHashMap<>(options);
    overridden.put("model", model.trim());
    return Map.copyOf(overridden);
  }

  private boolean usesAutomaticStructuredOutput(Map<String, Object> options) {
    return "auto".equalsIgnoreCase(config.validationOutputMode())
      && options.containsKey("response_format");
  }
}

package nl.llm.storyteller.db;

import nl.llm.storyteller.core.graph.model.KnowledgeGraphDocument;

import java.util.Objects;

public record SessionSettings(
  SessionPrompts prompts,
  KnowledgeGraphDocument knowledgeGraph,
  Double temperature,
  Boolean streamingEnabled,
  Boolean validationEnabled,
  Boolean graphEnabled,
  Integer maxTokens,
  String contextMode,
  Integer contextWindow,
  String model,
  String validationModel,
  String memoryModel
) {
  public SessionSettings {
    if (Boolean.TRUE.equals(streamingEnabled) && Boolean.TRUE.equals(validationEnabled)) {
      throw new IllegalArgumentException("Streaming and validation cannot both be enabled.");
    }
    Objects.requireNonNull(prompts, "prompts");
    Objects.requireNonNull(knowledgeGraph, "knowledgeGraph");
    model = normalizeModel(model);
    validationModel = normalizeModel(validationModel);
    memoryModel = normalizeModel(memoryModel);
  }

  public SessionSettings(
    SessionPrompts prompts,
    KnowledgeGraphDocument knowledgeGraph,
    Double temperature,
    Boolean streamingEnabled,
    Boolean validationEnabled,
    Boolean graphEnabled,
    Integer maxTokens,
    String contextMode,
    Integer contextWindow
  ) {
    this(prompts, knowledgeGraph, temperature, streamingEnabled, validationEnabled, graphEnabled, maxTokens,
      contextMode, contextWindow, null, null, null);
  }

  public SessionSettings(
    SessionPrompts prompts,
    KnowledgeGraphDocument knowledgeGraph,
    Double temperature,
    Boolean streamingEnabled,
    Boolean validationEnabled,
    Boolean graphEnabled,
    Integer maxTokens,
    String contextMode,
    Integer contextWindow,
    String model
  ) {
    this(prompts, knowledgeGraph, temperature, streamingEnabled, validationEnabled, graphEnabled, maxTokens,
      contextMode, contextWindow, model, null, null);
  }

  public boolean streamingEnabled(boolean defaultValue) {
    return streamingEnabled != null ? streamingEnabled : defaultValue;
  }

  public boolean validationEnabled(boolean defaultValue) {
    return validationEnabled != null ? validationEnabled : defaultValue;
  }

  public boolean graphEnabled(boolean defaultValue) {
    return graphEnabled != null ? graphEnabled : defaultValue;
  }

  public SessionSettings(SessionPrompts prompts, KnowledgeGraphDocument knowledgeGraph, Double temperature) {
    this(prompts, knowledgeGraph, temperature, null, null, null, null);
  }

  public SessionSettings(
    SessionPrompts prompts,
    KnowledgeGraphDocument knowledgeGraph,
    Double temperature,
    Boolean streamingEnabled,
    Boolean validationEnabled,
    Boolean graphEnabled
  ) {
    this(prompts, knowledgeGraph, temperature, streamingEnabled, validationEnabled, graphEnabled, null);
  }

  public SessionSettings(
    SessionPrompts prompts,
    KnowledgeGraphDocument knowledgeGraph,
    Double temperature,
    Boolean streamingEnabled,
    Boolean validationEnabled,
    Boolean graphEnabled,
    Integer maxTokens
  ) {
    this(prompts, knowledgeGraph, temperature, streamingEnabled, validationEnabled, graphEnabled, maxTokens,
      null, null);
  }

  public SessionSettings(SessionPrompts prompts, KnowledgeGraphDocument knowledgeGraph) {
    this(prompts, knowledgeGraph, null);
  }

  /** Whether this session picks its own context mode, or inherits chat.contextMode. */
  public String contextMode(String defaultValue) {
    return contextMode != null && !contextMode.isBlank() ? contextMode : defaultValue;
  }

  /** Whether this session knows the model's window, or inherits chat.contextWindow. */
  public int contextWindow(int defaultValue) {
    return contextWindow != null ? contextWindow : defaultValue;
  }

  /** Whether this session picks its own chat model, or inherits model.chat. */
  public String model(String defaultValue) {
    return model != null ? model : defaultValue;
  }

  /** Whether this session picks its own validation model, or inherits model.validator. */
  public String validationModel(String defaultValue) {
    return validationModel != null ? validationModel : defaultValue;
  }

  /** Whether this session picks its own memory model, or inherits memory.http.model/model.chat. */
  public String memoryModel(String defaultValue) {
    return memoryModel != null ? memoryModel : defaultValue;
  }

  private static String normalizeModel(String value) {
    return value == null || value.isBlank() ? null : value.trim();
  }
}

package nl.llm.storyteller.core.service.openai;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;

class ModelCatalogTest {
  @Test
  @DisplayName("""
    Given a backend model listing with labels, context sizes, duplicates, and a non-chat model,
    When the listing is parsed,
    Then only usable chat models are returned in a stable order
    """)
  void shouldParseChatModels() throws Exception {
    List<ModelInfo> models = ModelCatalog.parse("""
      {"data":[
        {"id":"zeta","name":"Zeta","context_length":8192},
        {"id":"alpha","max_model_len":"131072"},
        {"id":"zeta","name":"duplicate"},
        {"id":"embedding","model_type":"embedding"},
        {"id":""}
      ]}
      """);

    assertEquals(List.of("alpha", "zeta"), models.stream().map(ModelInfo::id).toList());
    assertEquals(131072L, models.getFirst().contextWindow());
    assertNull(models.getFirst().label());
    assertEquals("Zeta", models.getLast().label());
    assertEquals(8192L, models.getLast().contextWindow());
  }

  @Test
  @DisplayName("""
    Given a response that is not a model listing,
    When it is parsed,
    Then a backend error is reported instead of an empty picker
    """)
  void shouldRejectInvalidListing() {
    assertThrows(java.io.IOException.class, () -> ModelCatalog.parse("{\"error\":\"unavailable\"}"));
    assertThrows(java.io.IOException.class, () -> ModelCatalog.parse("not json"));
  }
}

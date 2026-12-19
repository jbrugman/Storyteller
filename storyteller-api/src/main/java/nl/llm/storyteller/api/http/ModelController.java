package nl.llm.storyteller.api.http;

import io.javalin.config.JavalinConfig;
import io.javalin.http.Context;
import nl.llm.storyteller.core.service.openai.ModelCatalog;

import java.io.IOException;

public final class ModelController {
  private final ModelCatalog catalog;

  public ModelController(ModelCatalog catalog) {
    this.catalog = catalog;
  }

  public void register(JavalinConfig config) {
    config.routes.get("/v1/models", this::models);
  }

  private void models(Context context) throws IOException, InterruptedException {
    context.json(catalog.list());
  }
}

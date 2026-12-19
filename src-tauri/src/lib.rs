// IPC smoke test (frontend↔Rust). Keep until a real command replaces it — see AGENTS.md.
#[tauri::command]
fn greet(name: &str) -> String {
    format!("Hello, {}! You've been greeted from Rust!", name)
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    let mut builder = tauri::Builder::default().plugin(tauri_plugin_opener::init());

    // MCP debug bridge: debug builds only, localhost only.
    // The plugin's control socket is unauthenticated — never bind 0.0.0.0, never ship in release.
    #[cfg(debug_assertions)]
    {
        use tauri_plugin_mcp_bridge::Builder;
        builder = builder.plugin(Builder::new().bind_address("127.0.0.1").build());
    }

    builder
        .invoke_handler(tauri::generate_handler![greet])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}

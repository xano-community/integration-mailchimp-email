function "mailchimp_send_campaign" {
  description = "Create and send an email campaign"
  input {
    text list_id { description = "Audience/list ID to send to" }
    text subject { description = "Email subject line" }
    text from_name { description = "Sender name displayed to recipients" }
    text reply_to { description = "Reply-to email address" }
    text title? { description = "Internal campaign title" }
    text preview_text? { description = "Preview text shown in inbox previews" }
    text html { description = "HTML content of the email" }
  }
  stack {
    var $dc { value = $env.MAILCHIMP_API_KEY|split:"-"|last }
    var $campaign_title { value = $input.title ?? $input.subject }

    // Step 1: Create the campaign
    api.request {
      url = "https://" ~ $dc ~ ".api.mailchimp.com/3.0/campaigns"
      method = "POST"
      headers = ["Authorization: Basic " ~ (("anystring:" ~ $env.MAILCHIMP_API_KEY)|base64_encode), "Content-Type: application/json"]
      params = {
        type: "regular",
        recipients: { list_id: $input.list_id },
        settings: {
          subject_line: $input.subject,
          from_name: $input.from_name,
          reply_to: $input.reply_to,
          title: $campaign_title,
          preview_text: ($input.preview_text ?? "")
        }
      }
      mock = {
        "creates and sends campaign": { response: { status: 200, result: { id: "camp_abc123", type: "regular", status: "save", recipients: { list_id: "abc12345" } } } }
      }
    } as $create_result

    precondition ($create_result.response.status == 200) {
      error_type = "standard"
      error = "Mailchimp create campaign error: " ~ ($create_result.response.result|json_encode)
    }

    var $campaign_id { value = $create_result.response.result|get:"id" }

    // Step 2: Set the campaign content
    api.request {
      url = "https://" ~ $dc ~ ".api.mailchimp.com/3.0/campaigns/" ~ $campaign_id ~ "/content"
      method = "PUT"
      headers = ["Authorization: Basic " ~ (("anystring:" ~ $env.MAILCHIMP_API_KEY)|base64_encode), "Content-Type: application/json"]
      params = {
        html: $input.html
      }
      mock = {
        "creates and sends campaign": { response: { status: 200, result: { plain_text: "Welcome!", html: "<p>Welcome!</p>" } } }
      }
    } as $content_result

    precondition ($content_result.response.status == 200) {
      error_type = "standard"
      error = "Mailchimp set content error: " ~ ($content_result.response.result|json_encode)
    }

    // Step 3: Send the campaign
    api.request {
      url = "https://" ~ $dc ~ ".api.mailchimp.com/3.0/campaigns/" ~ $campaign_id ~ "/actions/send"
      method = "POST"
      headers = ["Authorization: Basic " ~ (("anystring:" ~ $env.MAILCHIMP_API_KEY)|base64_encode), "Content-Type: application/json"]
      params = {}
      mock = {
        "creates and sends campaign": { response: { status: 204, result: "" } }
      }
    } as $send_result

    precondition ($send_result.response.status == 204) {
      error_type = "standard"
      error = "Mailchimp send campaign error: " ~ ($send_result.response.result|json_encode)
    }

    var $result {
      value = {
        campaign_id: $campaign_id,
        status: "sent"
      }
    }
  }
  response = $result

  test "creates and sends campaign" {
    input = { list_id: "abc12345", subject: "Welcome", from_name: "Acme", reply_to: "info@acme.com", html: "<p>Welcome!</p>" }
    expect.to_not_be_null ($response.campaign_id)
    expect.to_equal ($response.status) { value = "sent" }
  }
}
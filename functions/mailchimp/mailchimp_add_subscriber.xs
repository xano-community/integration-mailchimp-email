function "mailchimp_add_subscriber" {
  description = "Add or update a subscriber to a Mailchimp list/audience"
  input {
    text list_id { description = "Mailchimp audience/list ID" }
    email email { description = "Subscriber email address" }
    text status?="subscribed" { description = "Status: subscribed, unsubscribed, cleaned, pending, transactional" }
    text status_if_new?="subscribed" { description = "Status for new subscribers if contact already exists" }
    json merge_fields? { description = "Merge field values, e.g. {FNAME: 'John', LNAME: 'Doe'}" }
    json tags? { description = "Array of tag names to apply" }
  }
  stack {
    // Extract data center from API key (format: key-dc)
    var $dc { value = $env.MAILCHIMP_API_KEY|split:"-"|last }

    // Generate subscriber hash (MD5 of lowercase email)
    var $subscriber_hash { value = $input.email|to_lower|md5 }

    var $params {
      value = {
        email_address: $input.email,
        status_if_new: $input.status_if_new
      }
    }
    var.update $params { value = $params|set_ifnotnull:"status":$input.status }
    var.update $params { value = $params|set_ifnotnull:"merge_fields":$input.merge_fields }
    var.update $params { value = $params|set_ifnotnull:"tags":$input.tags }

    api.request {
      url = "https://" ~ $dc ~ ".api.mailchimp.com/3.0/lists/" ~ $input.list_id ~ "/members/" ~ $subscriber_hash
      method = "PUT"
      headers = ["Authorization: Basic " ~ (("anystring:" ~ $env.MAILCHIMP_API_KEY)|base64_encode), "Content-Type: application/json"]
      params = $params
      mock = {
        "adds subscriber successfully": { response: { status: 200, result: { id: "abc123def456", email_address: "user@example.com", status: "subscribed", list_id: "abc12345", full_name: "Jane Doe", timestamp_opt: "2024-01-15T10:30:00+00:00" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Mailchimp API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "adds subscriber successfully" {
    input = { list_id: "abc12345", email: "user@example.com", merge_fields: { FNAME: "Jane", LNAME: "Doe" } }
    expect.to_equal ($response.email_address) { value = "user@example.com" }
    expect.to_equal ($response.status) { value = "subscribed" }
  }
}
require "rails_helper"

RSpec.describe "Admin events", type: :request do
  let(:auth) do
    { "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials("admin", "secret") }
  end

  describe "authentication" do
    it "rejects requests without credentials" do
      get admin_events_path
      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects a wrong password" do
      get admin_events_path, headers: { "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials("admin", "wrong-secret") }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /admin" do
    it "redirects /admin to events" do
      get "/admin", headers: auth
      expect(response).to redirect_to("/admin/events")
    end
  end

  describe "GET /admin/events" do
    it "lists events" do
      create(:event, name: "Demo Event 123")
      get admin_events_path, headers: auth

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Demo Event 123")
    end
  end

  describe "GET /admin/events/:id" do
    it "shows the event" do
      event = create(:event, name: "Demo Event 123")
      get admin_event_path(event), headers: auth

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Demo Event 123")
    end
  end

  describe "POST /admin/events" do
    it "creates an event" do
      expect {
        post admin_events_path, params: { event: attributes_for(:event, price: "12.50") }, headers: auth
      }.to change(Event, :count).by(1)

      expect(response).to redirect_to(admin_event_path(Event.last))
      expect(Event.last.price_cents).to eq(1250)
    end

    it "re-renders the form when invalid" do
      expect {
        post admin_events_path, params: { event: attributes_for(:event, name: "") }, headers: auth
      }.not_to change(Event, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH /admin/events/:id" do
    it "updates the event" do
      event = create(:event)
      patch admin_event_path(event), params: { event: { name: "New" } }, headers: auth

    expect(response).to redirect_to(admin_event_path(event))
      expect(event.reload.name).to eq("New")
    end

    it "re-renders the form when invalid" do
      event = create(:event, name: "Original Name")
      patch admin_event_path(event), params: { event: { name: "" } }, headers: auth

      expect(response).to have_http_status(:unprocessable_content)
      expect(event.reload.name).to eq("Original Name")
    end
  end
end

defmodule AppduaWeb.RadioLive.Form do
  # Mengimport modul LiveView dari appdua_web
  use AppduaWeb, :live_view

  # Mengimport modul Inventory dan Radio dari domain aplikasi
  alias Appdua.Inventory
  alias Appdua.Inventory.Radio

  # Implementasi render/1 - Menghasilkan template HEEx untuk menampilkan form
  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage radio records in your database.</:subtitle>
      </.header>

      <%!-- # Form untuk membuat/edit radio
      # phx-change="validate" - memvalidasi input saat berubah
      # phx-submit="save" - menyimpan data saat form disubmit --%>
      <.form for={@form} id="radio-form" phx-change="validate" phx-submit="save">
        <%!-- # Input field untuk nama radio --%>
        <.input field={@form[:name]} type="text" label="Name" />
        <%!-- # Input field untuk kode radio --%>
        <.input field={@form[:code]} type="text" label="Code" />
        <footer>
          <%!-- # Tombol save dengan loading state --%>
          <.button phx-disable-with="Saving..." variant="primary">Save Radio</.button>
          <%!-- # Tombol cancel yang kembali ke halaman sebelumnya --%>
          <.button navigate={return_path(@return_to, @radio)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  # Mount dipanggil saat LiveView pertama kali dimuat
  # params - parameter dari URL
  # _session - data session (tidak digunakan)
  # socket - socket LiveView
  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     # Menentukan URL tujuan (index atau show) setelah action selesai
     |> assign(:return_to, return_to(params["return_to"]))
     # Menerapkan action berdasarkan live_action (:new atau :edit)
     |> apply_action(socket.assigns.live_action, params)}
  end

  # Mengkonversi parameter return_to menjadi string yang valid
  # Jika "show" maka tetap "show", selain itu default ke "index"
  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  # Menerapkan action berdasarkan jenisnya (edit atau new)
  # Untuk mode edit - mengambil data radio dari database
  defp apply_action(socket, :edit, %{"id" => id}) do
    # Mengambil radio berdasarkan ID
    radio = Inventory.get_radio!(id)

    socket
    # Menetapkan judul halaman
    |> assign(:page_title, "Edit Radio")
    # Menyimpan data radio untuk digunakan di template
    |> assign(:radio, radio)
    # Membuat form dari changeset untuk edit
    |> assign(:form, to_form(Inventory.change_radio(radio)))
  end

  # Untuk mode new - membuat radio kosong baru
  defp apply_action(socket, :new, _params) do
    # Membuat struct Radio kosong
    radio = %Radio{}

    socket
    |> assign(:page_title, "New Radio")
    |> assign(:radio, radio)
    # Membuat form kosong untuk input data baru
    |> assign(:form, to_form(Inventory.change_radio(radio)))
  end

  # Menangani event validasi form saat input berubah
  # radio_params - parameter yang berasal dari form input
  # socket - socket LiveView saat ini
  @impl true
  def handle_event("validate", %{"radio" => radio_params}, socket) do
    # Membuat changeset baru dengan parameter yang divalidasi
    changeset = Inventory.change_radio(socket.assigns.radio, radio_params)
    # Mengupdate form dengan changeset hasil validasi
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  # Menangani event submit form (tombol Save diklik)
  def handle_event("save", %{"radio" => radio_params}, socket) do
    # Memanggil fungsi save_radio dengan action yang sesuai (:edit atau :new)
    save_radio(socket, socket.assigns.live_action, radio_params)
  end

  # Menyimpan perubahan radio untuk mode edit
  defp save_radio(socket, :edit, radio_params) do
    # Memanggil fungsi update_radio dari module Inventory
    case Inventory.update_radio(socket.assigns.radio, radio_params) do
      # Jika berhasil - menampilkan pesan sukses dan navigasi ke halaman sebelumnya
      {:ok, radio} ->
        {:noreply,
         socket
         |> put_flash(:info, "Radio updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, radio))}

      # Jika gagal - menampilkan form dengan error
      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  # Menyimpan radio baru untuk mode new
  defp save_radio(socket, :new, radio_params) do
    # Memanggil fungsi create_radio dari module Inventory
    case Inventory.create_radio(radio_params) do
      # Jika berhasil - menampilkan pesan sukses dan navigasi
      {:ok, radio} ->
        {:noreply,
         socket
         |> put_flash(:info, "Radio created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, radio))}

      # Jika gagal - menampilkan form dengan error
      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  # Menentukan path tujuan berdasarkan return_to dan radio
  # Untuk "index" - mengarah ke halaman list radio
  defp return_path("index", _radio), do: ~p"/radios"
  # Untuk "show" - mengarah ke halaman detail radio
  defp return_path("show", radio), do: ~p"/radios/#{radio}"
end

# frozen_string_literal: true

# Real tenant schemas for consolidation specs. Consolidation issues DDL (CREATE/DROP
# SCHEMA via Apartment) and switches schemas, neither of which fits inside the
# per-example fixture transaction, so a spec including this context runs without it
# and resets the public schema, the main tenant, and the extra tenants itself.
RSpec.shared_context 'with consolidation tenants' do
  self.use_transactional_tests = false

  let(:test_png) { Rails.root.join('spec/support/brands/logos/TGDF.png') }
  let(:main_site) { Site.find_by(tenant_name: 'main') }

  before { reset_consolidation_state! }
  after { reset_consolidation_state! }

  def extra_tenants
    %w[spec_cons_b spec_cons_asset 2023tgdf]
  end

  def seeded_models
    [ Sponsor, SponsorLevel, Partner, PartnerType, AgendasSpeaker, AgendasTagging, Agenda, Speaker, AgendaTag, Room,
      AgendaTime, AgendaDay, Game, Attachment, News ]
  end

  # A dangling Site whose schema is dropped would break the next example's
  # Site.find_each, so both are cleared together.
  def reset_consolidation_state!
    in_public do
      seeded_models.each { |model| model.unscoped.delete_all }
      ActiveStorage::Attachment.where(record_type: seeded_models.map(&:name)).delete_all
      ActiveStorage::Blob.where.missing(:attachments).delete_all
      Site.where(tenant_name: extra_tenants).delete_all
      AdminUser.delete_all
    end
    within_tenant(main_site) { seeded_models.each { |model| model.unscoped.delete_all } }
    extra_tenants.each { |name| drop_tenant(name) }
  end

  def drop_tenant(name)
    Apartment::Tenant.drop(name)
  rescue StandardError
    nil
  end

  def silently
    original = $stdout
    $stdout = StringIO.new
    yield
  ensure
    $stdout = original
  end

  def run_task(name, *args)
    task = Rake::Task[name]
    task.reenable
    task.invoke(*args)
  end

  def create_tenant_site(tenant_name)
    create(:site, name: tenant_name, domain: "#{tenant_name.dasherize}.example.test", tenant_name: tenant_name)
  end

  def within_tenant(site, &block)
    Apartment::Tenant.switch(site.tenant_name) do
      ActsAsTenant.with_tenant(site, &block)
    end
  end

  def in_public(&block)
    Apartment::Tenant.switch('public', &block)
  end

  def public_count(model)
    in_public { model.unscoped.count }
  end

  def stored_files
    Dir.glob(File.join(ActiveStorage::Blob.service.root, '**', '*')).select { |path| File.file?(path) }
  end

  # site_id is set explicitly: save!(validate: false) skips acts_as_tenant's
  # before_validation tenant assignment, so it would otherwise be nil.
  def seed_sponsor(site, level_name:, sponsor_name:, with_logo: false, logo_file: test_png, logo_name: File.basename(logo_file))
    within_tenant(site) do
      level = SponsorLevel.new(site_id: site.id)
      level[:name] = level_name
      level.save!(validate: false)

      sponsor = Sponsor.new(site_id: site.id, level_id: level.id)
      sponsor[:name] = sponsor_name
      sponsor.logo = Rack::Test::UploadedFile.new(logo_file, 'image/png', original_filename: logo_name) if with_logo
      sponsor.save!(validate: false)
      sponsor
    end
  end

  def seed_partner(site, type_name:, partner_name:, with_logo: false)
    within_tenant(site) do
      type = PartnerType.new(site_id: site.id)
      type[:name] = type_name
      type.save!(validate: false)

      partner = Partner.new(site_id: site.id, type_id: type.id)
      partner[:name] = partner_name
      partner.logo = Rack::Test::UploadedFile.new(test_png, 'image/png') if with_logo
      partner.save!(validate: false)
      partner
    end
  end

  def seed_game(site, name:, as: Game, with_thumbnail: false)
    within_tenant(site) do
      game = as.new(site_id: site.id)
      game[:name] = name
      game.thumbnail = Rack::Test::UploadedFile.new(test_png, 'image/png') if with_thumbnail
      game.save!(validate: false)
      game
    end
  end

  # One agenda with its whole graph: a day, a time, a room, a speaker and, when named,
  # a tag. begin_at keeps the date prefix older data carries, written past the setter.
  def seed_agenda(site, subject:, speaker_slug:, tag_name: nil, with_avatar: false)
    within_tenant(site) do
      time = seed_agenda_time(site, day_label: 'Day 1', time_label: 'Morning')
      room = save_raw(Room.new(site_id: site.id, name: 'Hall'))
      speaker = Speaker.new(site_id: site.id, slug: speaker_slug, name: speaker_slug)
      speaker.avatar = Rack::Test::UploadedFile.new(test_png, 'image/png') if with_avatar
      save_raw(speaker)
      agenda = Agenda.new(site_id: site.id, time_id: time.id, room_id: room.id, subject: subject)
      agenda[:begin_at] = '2026-07-16 16:30'
      save_raw(agenda)
      save_raw(AgendasSpeaker.new(site_id: site.id, agenda_id: agenda.id, speaker_id: speaker.id))
      if tag_name
        tag = save_raw(AgendaTag.new(site_id: site.id, name: tag_name))
        save_raw(AgendasTagging.new(site_id: site.id, agenda_id: agenda.id, agenda_tag_id: tag.id))
      end
      agenda
    end
  end

  # A news item as older data holds it: title and content written past Mobility, and
  # the author a polymorphic pair the item names however it likes.
  def seed_news(site, slug:, title:, content: nil, author: nil, status: :published, with_thumbnail: false)
    within_tenant(site) do
      news = News.new(site_id: site.id, slug: slug, author: author, status: status)
      news[:title] = title
      news[:content] = content
      news.thumbnail = Rack::Test::UploadedFile.new(test_png, 'image/png') if with_thumbnail
      save_raw(news)
    end
  end

  def save_raw(record)
    record.save!(validate: false)
    record
  end

  def seed_agenda_time(site, day_label:, time_label:)
    within_tenant(site) do
      day = AgendaDay.new(site_id: site.id, label: day_label)
      day.save!(validate: false)

      time = AgendaTime.new(site_id: site.id, day_id: day.id, label: time_label)
      time.save!(validate: false)
      time
    end
  end
end

# A group serves from the public schema once its switch is deployed, where Apartment
# pins each of its tables to public. Its dump tasks still carry the move that ran
# before it, so a spec including this context with the group's module puts the
# group's models back in the tenant schemas for the example. The table names change
# in an around hook, which wraps every before and after hook, so the consolidation
# reset reaches the tenant tables too. An STI subclass keeps the table name it first
# read from its base class, so every subclass loaded by then follows the base class.
RSpec.shared_context 'with a group before its switch' do |group|
  let(:switched_models) { group.targets.map(&:constantize) }

  around do |example|
    pinned = switched_models.to_h { |model| [ model, model.table_name ] }
    pin_tables(pinned.transform_values { |name| name.split('.', 2).last })
    example.run
  ensure
    pin_tables(pinned)
  end

  before do
    allow(Apartment).to receive(:excluded_models).and_return(Apartment.excluded_models - group.targets)
  end

  def pin_tables(names)
    names.each do |model, name|
      [ model, *model.descendants ].each { |klass| klass.table_name = name }
    end
  end
end

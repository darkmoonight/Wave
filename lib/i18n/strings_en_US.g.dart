///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEnUs = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.enUs,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en-US>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// en-US: 'Wave'
	String get app_name => 'Wave';

	/// en-US: 'Library'
	String get library => 'Library';

	/// en-US: 'Radio'
	String get radio => 'Radio';

	/// en-US: 'Online'
	String get online => 'Online';

	/// en-US: 'Settings'
	String get settings => 'Settings';

	/// en-US: 'Settings'
	String get settings_full => 'Settings';

	/// en-US: 'Tracks'
	String get tracks => 'Tracks';

	/// en-US: 'Albums'
	String get albums => 'Albums';

	/// en-US: 'Artists'
	String get artists => 'Artists';

	/// en-US: 'Folders'
	String get folders => 'Folders';

	/// en-US: 'Playlists'
	String get playlists => 'Playlists';

	/// en-US: 'Internet'
	String get internet => 'Internet';

	/// en-US: 'FM'
	String get fm => 'FM';

	/// en-US: 'Top'
	String get top => 'Top';

	/// en-US: 'Nearby'
	String get nearby => 'Nearby';

	/// en-US: 'Tags'
	String get tags => 'Tags';

	/// en-US: 'Favorites'
	String get favorites => 'Favorites';

	/// en-US: 'Trending'
	String get trending => 'Trending';

	/// en-US: 'Search'
	String get search => 'Search';

	/// en-US: 'Search…'
	String get search_hint => 'Search…';

	/// en-US: 'Retry'
	String get retry => 'Retry';

	/// en-US: 'Cancel'
	String get cancel => 'Cancel';

	/// en-US: 'Confirm'
	String get confirm => 'Confirm';

	/// en-US: 'No music yet. Add folders in Settings.'
	String get empty_library => 'No music yet. Add folders in Settings.';

	/// en-US: 'No stations yet. Search or browse Top.'
	String get empty_radio => 'No stations yet. Search or browse Top.';

	/// en-US: 'Pick a provider and explore music.'
	String get empty_online => 'Pick a provider and explore music.';

	/// en-US: 'Tune a frequency or add a preset.'
	String get empty_fm => 'Tune a frequency or add a preset.';

	/// en-US: 'Now playing'
	String get now_playing => 'Now playing';

	/// en-US: 'Queue'
	String get queue => 'Queue';

	/// en-US: 'LIVE'
	String get live => 'LIVE';

	/// en-US: 'Unknown title'
	String get unknown_title => 'Unknown title';

	/// en-US: 'Unknown artist'
	String get unknown_artist => 'Unknown artist';

	/// en-US: 'Appearance'
	String get appearance => 'Appearance';

	/// en-US: 'Theme'
	String get theme => 'Theme';

	/// en-US: 'System'
	String get system => 'System';

	/// en-US: 'Light'
	String get light => 'Light';

	/// en-US: 'Dark'
	String get dark => 'Dark';

	/// en-US: 'AMOLED theme'
	String get amoled_theme => 'AMOLED theme';

	/// en-US: 'Dynamic color'
	String get material_color => 'Dynamic color';

	/// en-US: 'Color palette'
	String get color_palette => 'Color palette';

	/// en-US: 'App font'
	String get app_font => 'App font';

	/// en-US: 'Library folders'
	String get library_folders => 'Library folders';

	/// en-US: 'Add folder'
	String get add_folder => 'Add folder';

	/// en-US: 'About'
	String get about => 'About';

	/// en-US: 'Version'
	String get version => 'Version';

	/// en-US: 'Your music library'
	String get onboarding_title1 => 'Your music library';

	/// en-US: 'Scan local folders and play tracks, albums, and playlists offline.'
	String get onboarding_subtitle1 => 'Scan local folders and play tracks, albums, and playlists offline.';

	/// en-US: 'Radio & FM'
	String get onboarding_title2 => 'Radio & FM';

	/// en-US: 'Browse thousands of internet radio stations and tune FM presets with live streams.'
	String get onboarding_subtitle2 => 'Browse thousands of internet radio stations and tune FM presets with live streams.';

	/// en-US: 'Online music'
	String get onboarding_title3 => 'Online music';

	/// en-US: 'Discover free tracks and playlists from Audius, right inside Wave.'
	String get onboarding_subtitle3 => 'Discover free tracks and playlists from Audius, right inside Wave.';

	/// en-US: 'Set up Wave'
	String get onboarding_title4 => 'Set up Wave';

	/// en-US: 'Grant permissions and add the folders where your music lives.'
	String get onboarding_subtitle4 => 'Grant permissions and add the folders where your music lives.';

	/// en-US: 'Get started'
	String get get_started => 'Get started';

	/// en-US: 'Interface'
	String get interface => 'Interface';

	/// en-US: 'Sound & devices'
	String get sound_devices => 'Sound & devices';

	/// en-US: 'Radio & FM'
	String get radio_and_fm => 'Radio & FM';

	/// en-US: 'Excluded folders'
	String get excluded_folders => 'Excluded folders';

	/// en-US: 'Exclude folder'
	String get add_excluded_folder => 'Exclude folder';

	/// en-US: 'Bind stream'
	String get bind_stream => 'Bind stream';

	/// en-US: 'Search Radio Browser and link a stream to this frequency.'
	String get bind_stream_hint => 'Search Radio Browser and link a stream to this frequency.';

	/// en-US: 'No stream linked to this preset. Bind a Radio Browser stream to play.'
	String get fm_no_stream => 'No stream linked to this preset. Bind a Radio Browser stream to play.';

	/// en-US: 'Audius'
	String get provider_audius => 'Audius';

	/// en-US: 'Free music catalog powered by Audius.'
	String get online_source_info => 'Free music catalog powered by Audius.';

	/// en-US: 'Mobile data'
	String get metered_warning_title => 'Mobile data';

	/// en-US: 'You are on a metered connection. Streaming may use mobile data.'
	String get metered_warning_body => 'You are on a metered connection. Streaming may use mobile data.';

	/// en-US: 'Play'
	String get play => 'Play';

	/// en-US: 'Pause'
	String get pause => 'Pause';

	/// en-US: 'Next'
	String get next => 'Next';

	/// en-US: 'Previous'
	String get previous => 'Previous';

	/// en-US: 'Shuffle'
	String get shuffle => 'Shuffle';

	/// en-US: 'Repeat'
	String get repeat => 'Repeat';

	/// en-US: 'Sleep timer'
	String get sleep_timer => 'Sleep timer';

	/// en-US: 'Hardware FM is not available. Streams will be used when possible.'
	String get fm_unsupported => 'Hardware FM is not available. Streams will be used when possible.';

	/// en-US: 'Scan'
	String get fm_scan => 'Scan';

	/// en-US: 'Presets'
	String get fm_presets => 'Presets';

	/// en-US: 'No Internet'
	String get no_internet => 'No Internet';

	/// en-US: 'Back online'
	String get back_online => 'Back online';

	/// en-US: 'Cannot reach server. Check DNS or VPN.'
	String get network_dns_error => 'Cannot reach server. Check DNS or VPN.';

	/// en-US: 'Request timed out. Try again.'
	String get network_timeout => 'Request timed out. Try again.';

	/// en-US: 'Server error. Try again later.'
	String get server_error => 'Server error. Try again later.';

	/// en-US: 'Something went wrong'
	String get error => 'Something went wrong';

	/// en-US: 'Purple'
	String get color_palette_purple => 'Purple';

	/// en-US: 'Violet'
	String get color_palette_violet => 'Violet';

	/// en-US: 'Indigo'
	String get color_palette_indigo => 'Indigo';

	/// en-US: 'Blue'
	String get color_palette_blue => 'Blue';

	/// en-US: 'Azure'
	String get color_palette_azure => 'Azure';

	/// en-US: 'Cyan'
	String get color_palette_cyan => 'Cyan';

	/// en-US: 'Teal'
	String get color_palette_teal => 'Teal';

	/// en-US: 'Green'
	String get color_palette_green => 'Green';

	/// en-US: 'Emerald'
	String get color_palette_emerald => 'Emerald';

	/// en-US: 'Amber'
	String get color_palette_amber => 'Amber';

	/// en-US: 'Orange'
	String get color_palette_orange => 'Orange';

	/// en-US: 'Coral'
	String get color_palette_coral => 'Coral';

	/// en-US: 'Red'
	String get color_palette_red => 'Red';

	/// en-US: 'Rose'
	String get color_palette_rose => 'Rose';

	/// en-US: 'Pink'
	String get color_palette_pink => 'Pink';

	/// en-US: 'Slate'
	String get color_palette_slate => 'Slate';

	/// en-US: 'Charcoal'
	String get color_palette_charcoal => 'Charcoal';

	/// en-US: 'Navy'
	String get color_palette_navy => 'Navy';

	/// en-US: 'Ubuntu'
	String get font_ubuntu => 'Ubuntu';

	/// en-US: 'System'
	String get font_system => 'System';

	/// en-US: 'DM Sans'
	String get font_dm_sans => 'DM Sans';

	/// en-US: 'Figtree'
	String get font_figtree => 'Figtree';

	/// en-US: 'Inter'
	String get font_inter => 'Inter';

	/// en-US: 'Manrope'
	String get font_manrope => 'Manrope';

	/// en-US: 'Montserrat'
	String get font_montserrat => 'Montserrat';

	/// en-US: 'Nunito'
	String get font_nunito => 'Nunito';

	/// en-US: 'Outfit'
	String get font_outfit => 'Outfit';

	/// en-US: 'Poppins'
	String get font_poppins => 'Poppins';

	/// en-US: 'Raleway'
	String get font_raleway => 'Raleway';

	/// en-US: 'Rubik'
	String get font_rubik => 'Rubik';

	/// en-US: 'Space Grotesk'
	String get font_space_grotesk => 'Space Grotesk';

	/// en-US: 'Add custom station'
	String get add_custom_station => 'Add custom station';

	/// en-US: 'Add to playlist'
	String get add_to_playlist => 'Add to playlist';

	/// en-US: 'Add to queue'
	String get add_to_queue => 'Add to queue';

	/// en-US: 'Added to playlist'
	String get added_to_playlist => 'Added to playlist';

	/// en-US: 'Album sort'
	String get album_sort => 'Album sort';

	/// en-US: 'Any'
	String get any => 'Any';

	/// en-US: 'Auto'
	String get auto => 'Auto';

	/// en-US: 'Cancel timer'
	String get cancel_timer => 'Cancel timer';

	/// en-US: 'This item can't be replayed'
	String get cannot_replay => 'This item can\'t be replayed';

	/// en-US: 'Clear history'
	String get clear_history => 'Clear history';

	/// en-US: 'Remove all play history?'
	String get clear_history_message => 'Remove all play history?';

	/// en-US: 'Clear library index'
	String get clear_library_index => 'Clear library index';

	/// en-US: 'Remove all indexed tracks? Your files are not deleted.'
	String get clear_library_index_message => 'Remove all indexed tracks? Your files are not deleted.';

	/// en-US: 'Clear'
	String get clear_queue => 'Clear';

	/// en-US: 'Close'
	String get close => 'Close';

	/// en-US: 'Codec filter'
	String get codec_filter => 'Codec filter';

	/// en-US: 'Countries'
	String get countries => 'Countries';

	/// en-US: 'Crossfade'
	String get crossfade => 'Crossfade';

	/// en-US: 'Data'
	String get data => 'Data';

	/// en-US: 'Default tab'
	String get default_tab => 'Default tab';

	/// en-US: 'Delete playlist'
	String get delete_playlist => 'Delete playlist';

	/// en-US: 'Done'
	String get done => 'Done';

	/// en-US: 'Lower volume on interruptions'
	String get duck_on_focus_loss => 'Lower volume on interruptions';

	/// en-US: 'Earlier'
	String get earlier => 'Earlier';

	/// en-US: 'No favorite stations yet.'
	String get empty_favorite_stations => 'No favorite stations yet.';

	/// en-US: 'No library folders yet.'
	String get empty_folders => 'No library folders yet.';

	/// en-US: 'Nothing played yet.'
	String get empty_history => 'Nothing played yet.';

	/// en-US: 'This playlist is empty.'
	String get empty_playlist => 'This playlist is empty.';

	/// en-US: 'No playlists yet.'
	String get empty_playlists => 'No playlists yet.';

	/// en-US: 'The queue is empty.'
	String get empty_queue => 'The queue is empty.';

	/// en-US: 'Enter frequency'
	String get enter_frequency => 'Enter frequency';

	/// en-US: 'Equalizer'
	String get equalizer => 'Equalizer';

	/// en-US: 'Enable equalizer'
	String get equalizer_enable => 'Enable equalizer';

	/// en-US: 'The equalizer is not available on this device.'
	String get equalizer_unavailable => 'The equalizer is not available on this device.';

	/// en-US: 'This field is required'
	String get field_required => 'This field is required';

	/// en-US: 'No stations found.'
	String get fm_no_stations => 'No stations found.';

	/// en-US: 'Show RDS text'
	String get fm_rds => 'Show RDS text';

	/// en-US: 'Region'
	String get fm_region => 'Region';

	/// en-US: 'Europe'
	String get fm_region_europe => 'Europe';

	/// en-US: 'Japan'
	String get fm_region_japan => 'Japan';

	/// en-US: 'OIRT (Eastern Europe)'
	String get fm_region_oirt => 'OIRT (Eastern Europe)';

	/// en-US: 'Americas'
	String get fm_region_usa => 'Americas';

	/// en-US: 'Scanning the band…'
	String get fm_scanning => 'Scanning the band…';

	/// en-US: 'Tuning step'
	String get fm_step => 'Tuning step';

	/// en-US: 'FM radio is not available on this device.'
	String get fm_unavailable => 'FM radio is not available on this device.';

	/// en-US: 'Gapless playback'
	String get gapless => 'Gapless playback';

	/// en-US: 'Genres'
	String get genres => 'Genres';

	/// en-US: 'Grid columns'
	String get grid_columns => 'Grid columns';

	/// en-US: 'Go to album'
	String get go_to_album => 'Go to album';

	/// en-US: 'Go to artist'
	String get go_to_artist => 'Go to artist';

	/// en-US: 'Grant permissions'
	String get grant_permissions => 'Grant permissions';

	/// en-US: 'Hide broken stations'
	String get hide_broken_stations => 'Hide broken stations';

	/// en-US: 'History'
	String get history => 'History';

	/// en-US: 'Frequency is out of range'
	String get invalid_frequency => 'Frequency is out of range';

	/// en-US: 'Enter a valid http(s) URL'
	String get invalid_url => 'Enter a valid http(s) URL';

	/// en-US: 'item'
	String get item => 'item';

	/// en-US: 'items'
	String get items => 'items';

	/// en-US: 'Language'
	String get language => 'Language';

	/// en-US: 'Languages'
	String get languages => 'Languages';

	/// en-US: 'Licenses'
	String get licenses => 'Licenses';

	/// en-US: 'Built with open-source software. Tap a package to read its license.'
	String get license_app_summary => 'Built with open-source software. Tap a package to read its license.';

	/// en-US: 'Dependencies'
	String get license_dependencies => 'Dependencies';

	/// en-US: 'packages'
	String get license_packages => 'packages';

	/// en-US: 'Project on GitHub'
	String get project_github => 'Project on GitHub';

	/// en-US: 'Warn on mobile data'
	String get metered_warning => 'Warn on mobile data';

	/// en-US: 'Minimum bitrate'
	String get min_bitrate => 'Minimum bitrate';

	/// en-US: 'Minimum track length'
	String get min_track_length => 'Minimum track length';

	/// en-US: 'min'
	String get minutes_short => 'min';

	/// en-US: 'More'
	String get more => 'More';

	/// en-US: 'Most played'
	String get most_played => 'Most played';

	/// en-US: 'Back'
	String get navigate_back => 'Back';

	/// en-US: 'New playlist'
	String get new_playlist => 'New playlist';

	/// en-US: 'No results'
	String get no_results => 'No results';

	/// en-US: 'Nothing is playing'
	String get nothing_playing => 'Nothing is playing';

	/// en-US: 'Off'
	String get off => 'Off';

	/// en-US: 'Open homepage'
	String get open_homepage => 'Open homepage';

	/// en-US: 'Could not open the link'
	String get open_link_failed => 'Could not open the link';

	/// en-US: 'Overview'
	String get overview => 'Overview';

	/// en-US: 'Pause when headset is unplugged'
	String get pause_on_headset_unplug => 'Pause when headset is unplugged';

	/// en-US: 'Audio files'
	String get permission_audio => 'Audio files';

	/// en-US: 'Notifications'
	String get permission_notifications => 'Notifications';

	/// en-US: 'Play next'
	String get play_next => 'Play next';

	/// en-US: 'Playback'
	String get playback => 'Playback';

	/// en-US: 'Playback speed'
	String get playback_speed => 'Playback speed';

	/// en-US: 'Colors from artwork'
	String get player_artwork_colors => 'Colors from artwork';

	/// en-US: 'Blurred player background'
	String get player_blur_background => 'Blurred player background';

	/// en-US: 'Playlist name'
	String get playlist_name => 'Playlist name';

	/// en-US: 'Radio country'
	String get radio_country => 'Radio country';

	/// en-US: 'Ready'
	String get ready => 'Ready';

	/// en-US: 'Recently added'
	String get recently_added => 'Recently added';

	/// en-US: 'Recently played'
	String get recently_played => 'Recently played';

	/// en-US: 'Remove'
	String get remove => 'Remove';

	/// en-US: 'Remove folder'
	String get remove_folder => 'Remove folder';

	/// en-US: 'Remove from playlist'
	String get remove_from_playlist => 'Remove from playlist';

	/// en-US: 'Rescan library'
	String get rescan_library => 'Rescan library';

	/// en-US: 'Show onboarding again'
	String get reset_onboarding => 'Show onboarding again';

	/// en-US: 'Resume when headset connects'
	String get resume_on_headset_connect => 'Resume when headset connects';

	/// en-US: 'Save'
	String get save => 'Save';

	/// en-US: 'Save preset'
	String get save_preset => 'Save preset';

	/// en-US: 'Scanning your folders…'
	String get scan_hint => 'Scanning your folders…';

	/// en-US: 'Scanning'
	String get scanning => 'Scanning';

	/// en-US: 'Search your library, radio and online music'
	String get search_prompt => 'Search your library, radio and online music';

	/// en-US: 's'
	String get seconds_short => 's';

	/// en-US: 'See all'
	String get see_all => 'See all';

	/// en-US: 'Seek down'
	String get seek_down => 'Seek down';

	/// en-US: 'Seek up'
	String get seek_up => 'Seek up';

	/// en-US: 'Skip'
	String get skip => 'Skip';

	/// en-US: 'Skip silence'
	String get skip_silence => 'Skip silence';

	/// en-US: 'Sort'
	String get sort => 'Sort';

	/// en-US: 'Album'
	String get sort_album => 'Album';

	/// en-US: 'Artist'
	String get sort_artist => 'Artist';

	/// en-US: 'Date added'
	String get sort_date_added => 'Date added';

	/// en-US: 'Duration'
	String get sort_duration => 'Duration';

	/// en-US: 'Play count'
	String get sort_play_count => 'Play count';

	/// en-US: 'Title'
	String get sort_title => 'Title';

	/// en-US: 'Station added'
	String get station_added => 'Station added';

	/// en-US: 'Station details'
	String get station_details => 'Station details';

	/// en-US: 'Station name'
	String get station_name => 'Station name';

	/// en-US: 'Stop'
	String get stop => 'Stop';

	/// en-US: 'Stream URL'
	String get stream_url => 'Stream URL';

	/// en-US: 'This week'
	String get this_week => 'This week';

	/// en-US: 'Time remaining'
	String get time_remaining => 'Time remaining';

	/// en-US: 'Today'
	String get today => 'Today';

	/// en-US: 'Toggle favorite'
	String get toggle_favorite => 'Toggle favorite';

	/// en-US: 'Top stations'
	String get top_stations => 'Top stations';

	/// en-US: 'Top tracks'
	String get top_tracks => 'Top tracks';

	/// en-US: 'Track sort'
	String get track_sort => 'Track sort';

	/// en-US: 'Yesterday'
	String get yesterday => 'Yesterday';

	/// en-US: 'Grid'
	String get grid => 'Grid';

	/// en-US: 'List'
	String get list => 'List';

	/// en-US: 'Library view'
	String get library_view_mode => 'Library view';

	/// en-US: 'Europe (87.5–108)'
	String get europe => 'Europe (87.5–108)';

	/// en-US: 'Japan (76–90)'
	String get japan => 'Japan (76–90)';

	/// en-US: 'Unknown album'
	String get unknown_album => 'Unknown album';

	/// en-US: 'Unknown genre'
	String get unknown_genre => 'Unknown genre';

	/// en-US: 'Wave playback'
	String get wave_playback_channel => 'Wave playback';

	/// en-US: 'Hz'
	String get unit_hz => 'Hz';

	/// en-US: 'MHz'
	String get unit_mhz => 'MHz';

	/// en-US: 'kHz'
	String get unit_khz => 'kHz';

	/// en-US: 'kbps'
	String get unit_kbps => 'kbps';

	/// en-US: 'Step up'
	String get step_up => 'Step up';

	/// en-US: 'Step down'
	String get step_down => 'Step down';

	/// en-US: '×$count'
	String times_played({required Object count}) => '×${count}';

	/// en-US: 'v$version'
	String version_short({required Object version}) => 'v${version}';

	/// en-US: 'Queue ($count)'
	String queue_count({required Object count}) => 'Queue (${count})';

	/// en-US: '$m min'
	String minutes_value({required Object m}) => '${m} min';

	/// en-US: 'Time remaining: $time'
	String time_remaining_value({required Object time}) => 'Time remaining: ${time}';

	/// en-US: 'Bind stream · $mhz MHz'
	String bind_stream_at({required Object mhz}) => 'Bind stream · ${mhz} MHz';

	/// en-US: ' · '
	String get meta_separator => ' · ';

	/// en-US: '(one) {$count track} (other) {$count tracks}'
	String tracks_count({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} track',
		other: '${count} tracks',
	);
}

/// The flat map containing all translations for locale <en-US>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app_name' => 'Wave',
			'library' => 'Library',
			'radio' => 'Radio',
			'online' => 'Online',
			'settings' => 'Settings',
			'settings_full' => 'Settings',
			'tracks' => 'Tracks',
			'albums' => 'Albums',
			'artists' => 'Artists',
			'folders' => 'Folders',
			'playlists' => 'Playlists',
			'internet' => 'Internet',
			'fm' => 'FM',
			'top' => 'Top',
			'nearby' => 'Nearby',
			'tags' => 'Tags',
			'favorites' => 'Favorites',
			'trending' => 'Trending',
			'search' => 'Search',
			'search_hint' => 'Search…',
			'retry' => 'Retry',
			'cancel' => 'Cancel',
			'confirm' => 'Confirm',
			'empty_library' => 'No music yet. Add folders in Settings.',
			'empty_radio' => 'No stations yet. Search or browse Top.',
			'empty_online' => 'Pick a provider and explore music.',
			'empty_fm' => 'Tune a frequency or add a preset.',
			'now_playing' => 'Now playing',
			'queue' => 'Queue',
			'live' => 'LIVE',
			'unknown_title' => 'Unknown title',
			'unknown_artist' => 'Unknown artist',
			'appearance' => 'Appearance',
			'theme' => 'Theme',
			'system' => 'System',
			'light' => 'Light',
			'dark' => 'Dark',
			'amoled_theme' => 'AMOLED theme',
			'material_color' => 'Dynamic color',
			'color_palette' => 'Color palette',
			'app_font' => 'App font',
			'library_folders' => 'Library folders',
			'add_folder' => 'Add folder',
			'about' => 'About',
			'version' => 'Version',
			'onboarding_title1' => 'Your music library',
			'onboarding_subtitle1' => 'Scan local folders and play tracks, albums, and playlists offline.',
			'onboarding_title2' => 'Radio & FM',
			'onboarding_subtitle2' => 'Browse thousands of internet radio stations and tune FM presets with live streams.',
			'onboarding_title3' => 'Online music',
			'onboarding_subtitle3' => 'Discover free tracks and playlists from Audius, right inside Wave.',
			'onboarding_title4' => 'Set up Wave',
			'onboarding_subtitle4' => 'Grant permissions and add the folders where your music lives.',
			'get_started' => 'Get started',
			'interface' => 'Interface',
			'sound_devices' => 'Sound & devices',
			'radio_and_fm' => 'Radio & FM',
			'excluded_folders' => 'Excluded folders',
			'add_excluded_folder' => 'Exclude folder',
			'bind_stream' => 'Bind stream',
			'bind_stream_hint' => 'Search Radio Browser and link a stream to this frequency.',
			'fm_no_stream' => 'No stream linked to this preset. Bind a Radio Browser stream to play.',
			'provider_audius' => 'Audius',
			'online_source_info' => 'Free music catalog powered by Audius.',
			'metered_warning_title' => 'Mobile data',
			'metered_warning_body' => 'You are on a metered connection. Streaming may use mobile data.',
			'play' => 'Play',
			'pause' => 'Pause',
			'next' => 'Next',
			'previous' => 'Previous',
			'shuffle' => 'Shuffle',
			'repeat' => 'Repeat',
			'sleep_timer' => 'Sleep timer',
			'fm_unsupported' => 'Hardware FM is not available. Streams will be used when possible.',
			'fm_scan' => 'Scan',
			'fm_presets' => 'Presets',
			'no_internet' => 'No Internet',
			'back_online' => 'Back online',
			'network_dns_error' => 'Cannot reach server. Check DNS or VPN.',
			'network_timeout' => 'Request timed out. Try again.',
			'server_error' => 'Server error. Try again later.',
			'error' => 'Something went wrong',
			'color_palette_purple' => 'Purple',
			'color_palette_violet' => 'Violet',
			'color_palette_indigo' => 'Indigo',
			'color_palette_blue' => 'Blue',
			'color_palette_azure' => 'Azure',
			'color_palette_cyan' => 'Cyan',
			'color_palette_teal' => 'Teal',
			'color_palette_green' => 'Green',
			'color_palette_emerald' => 'Emerald',
			'color_palette_amber' => 'Amber',
			'color_palette_orange' => 'Orange',
			'color_palette_coral' => 'Coral',
			'color_palette_red' => 'Red',
			'color_palette_rose' => 'Rose',
			'color_palette_pink' => 'Pink',
			'color_palette_slate' => 'Slate',
			'color_palette_charcoal' => 'Charcoal',
			'color_palette_navy' => 'Navy',
			'font_ubuntu' => 'Ubuntu',
			'font_system' => 'System',
			'font_dm_sans' => 'DM Sans',
			'font_figtree' => 'Figtree',
			'font_inter' => 'Inter',
			'font_manrope' => 'Manrope',
			'font_montserrat' => 'Montserrat',
			'font_nunito' => 'Nunito',
			'font_outfit' => 'Outfit',
			'font_poppins' => 'Poppins',
			'font_raleway' => 'Raleway',
			'font_rubik' => 'Rubik',
			'font_space_grotesk' => 'Space Grotesk',
			'add_custom_station' => 'Add custom station',
			'add_to_playlist' => 'Add to playlist',
			'add_to_queue' => 'Add to queue',
			'added_to_playlist' => 'Added to playlist',
			'album_sort' => 'Album sort',
			'any' => 'Any',
			'auto' => 'Auto',
			'cancel_timer' => 'Cancel timer',
			'cannot_replay' => 'This item can\'t be replayed',
			'clear_history' => 'Clear history',
			'clear_history_message' => 'Remove all play history?',
			'clear_library_index' => 'Clear library index',
			'clear_library_index_message' => 'Remove all indexed tracks? Your files are not deleted.',
			'clear_queue' => 'Clear',
			'close' => 'Close',
			'codec_filter' => 'Codec filter',
			'countries' => 'Countries',
			'crossfade' => 'Crossfade',
			'data' => 'Data',
			'default_tab' => 'Default tab',
			'delete_playlist' => 'Delete playlist',
			'done' => 'Done',
			'duck_on_focus_loss' => 'Lower volume on interruptions',
			'earlier' => 'Earlier',
			'empty_favorite_stations' => 'No favorite stations yet.',
			'empty_folders' => 'No library folders yet.',
			'empty_history' => 'Nothing played yet.',
			'empty_playlist' => 'This playlist is empty.',
			'empty_playlists' => 'No playlists yet.',
			'empty_queue' => 'The queue is empty.',
			'enter_frequency' => 'Enter frequency',
			'equalizer' => 'Equalizer',
			'equalizer_enable' => 'Enable equalizer',
			'equalizer_unavailable' => 'The equalizer is not available on this device.',
			'field_required' => 'This field is required',
			'fm_no_stations' => 'No stations found.',
			'fm_rds' => 'Show RDS text',
			'fm_region' => 'Region',
			'fm_region_europe' => 'Europe',
			'fm_region_japan' => 'Japan',
			'fm_region_oirt' => 'OIRT (Eastern Europe)',
			'fm_region_usa' => 'Americas',
			'fm_scanning' => 'Scanning the band…',
			'fm_step' => 'Tuning step',
			'fm_unavailable' => 'FM radio is not available on this device.',
			'gapless' => 'Gapless playback',
			'genres' => 'Genres',
			'grid_columns' => 'Grid columns',
			'go_to_album' => 'Go to album',
			'go_to_artist' => 'Go to artist',
			'grant_permissions' => 'Grant permissions',
			'hide_broken_stations' => 'Hide broken stations',
			'history' => 'History',
			'invalid_frequency' => 'Frequency is out of range',
			'invalid_url' => 'Enter a valid http(s) URL',
			'item' => 'item',
			'items' => 'items',
			'language' => 'Language',
			'languages' => 'Languages',
			'licenses' => 'Licenses',
			'license_app_summary' => 'Built with open-source software. Tap a package to read its license.',
			'license_dependencies' => 'Dependencies',
			'license_packages' => 'packages',
			'project_github' => 'Project on GitHub',
			'metered_warning' => 'Warn on mobile data',
			'min_bitrate' => 'Minimum bitrate',
			'min_track_length' => 'Minimum track length',
			'minutes_short' => 'min',
			'more' => 'More',
			'most_played' => 'Most played',
			'navigate_back' => 'Back',
			'new_playlist' => 'New playlist',
			'no_results' => 'No results',
			'nothing_playing' => 'Nothing is playing',
			'off' => 'Off',
			'open_homepage' => 'Open homepage',
			'open_link_failed' => 'Could not open the link',
			'overview' => 'Overview',
			'pause_on_headset_unplug' => 'Pause when headset is unplugged',
			'permission_audio' => 'Audio files',
			'permission_notifications' => 'Notifications',
			'play_next' => 'Play next',
			'playback' => 'Playback',
			'playback_speed' => 'Playback speed',
			'player_artwork_colors' => 'Colors from artwork',
			'player_blur_background' => 'Blurred player background',
			'playlist_name' => 'Playlist name',
			'radio_country' => 'Radio country',
			'ready' => 'Ready',
			'recently_added' => 'Recently added',
			'recently_played' => 'Recently played',
			'remove' => 'Remove',
			'remove_folder' => 'Remove folder',
			'remove_from_playlist' => 'Remove from playlist',
			'rescan_library' => 'Rescan library',
			'reset_onboarding' => 'Show onboarding again',
			'resume_on_headset_connect' => 'Resume when headset connects',
			'save' => 'Save',
			'save_preset' => 'Save preset',
			'scan_hint' => 'Scanning your folders…',
			'scanning' => 'Scanning',
			'search_prompt' => 'Search your library, radio and online music',
			'seconds_short' => 's',
			'see_all' => 'See all',
			'seek_down' => 'Seek down',
			'seek_up' => 'Seek up',
			'skip' => 'Skip',
			'skip_silence' => 'Skip silence',
			'sort' => 'Sort',
			'sort_album' => 'Album',
			'sort_artist' => 'Artist',
			'sort_date_added' => 'Date added',
			'sort_duration' => 'Duration',
			'sort_play_count' => 'Play count',
			'sort_title' => 'Title',
			'station_added' => 'Station added',
			'station_details' => 'Station details',
			'station_name' => 'Station name',
			'stop' => 'Stop',
			'stream_url' => 'Stream URL',
			'this_week' => 'This week',
			'time_remaining' => 'Time remaining',
			'today' => 'Today',
			'toggle_favorite' => 'Toggle favorite',
			'top_stations' => 'Top stations',
			'top_tracks' => 'Top tracks',
			'track_sort' => 'Track sort',
			'yesterday' => 'Yesterday',
			'grid' => 'Grid',
			'list' => 'List',
			'library_view_mode' => 'Library view',
			'europe' => 'Europe (87.5–108)',
			'japan' => 'Japan (76–90)',
			'unknown_album' => 'Unknown album',
			'unknown_genre' => 'Unknown genre',
			'wave_playback_channel' => 'Wave playback',
			'unit_hz' => 'Hz',
			'unit_mhz' => 'MHz',
			'unit_khz' => 'kHz',
			'unit_kbps' => 'kbps',
			'step_up' => 'Step up',
			'step_down' => 'Step down',
			'times_played' => ({required Object count}) => '×${count}',
			'version_short' => ({required Object version}) => 'v${version}',
			'queue_count' => ({required Object count}) => 'Queue (${count})',
			'minutes_value' => ({required Object m}) => '${m} min',
			'time_remaining_value' => ({required Object time}) => 'Time remaining: ${time}',
			'bind_stream_at' => ({required Object mhz}) => 'Bind stream · ${mhz} MHz',
			'meta_separator' => ' · ',
			'tracks_count' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} track', other: '${count} tracks', ), 
			_ => null,
		};
	}
}

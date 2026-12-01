///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsRuRu extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsRuRu({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ruRu,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ru-RU>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsRuRu _root = this; // ignore: unused_field

	@override 
	TranslationsRuRu $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsRuRu(meta: meta ?? this.$meta);

	// Translations
	@override String get app_name => 'Wave';
	@override String get library => 'Медиатека';
	@override String get radio => 'Радио';
	@override String get online => 'Онлайн';
	@override String get settings => 'Настройки';
	@override String get settings_full => 'Настройки';
	@override String get tracks => 'Треки';
	@override String get albums => 'Альбомы';
	@override String get artists => 'Артисты';
	@override String get folders => 'Папки';
	@override String get playlists => 'Плейлисты';
	@override String get internet => 'Интернет';
	@override String get fm => 'FM';
	@override String get top => 'Топ';
	@override String get nearby => 'Рядом';
	@override String get tags => 'Теги';
	@override String get favorites => 'Избранное';
	@override String get trending => 'В тренде';
	@override String get search => 'Поиск';
	@override String get search_hint => 'Поиск…';
	@override String get retry => 'Повторить';
	@override String get cancel => 'Отмена';
	@override String get confirm => 'Подтвердить';
	@override String get empty_library => 'Музыки пока нет. Добавьте папки в настройках.';
	@override String get empty_radio => 'Станций пока нет. Найдите или откройте Топ.';
	@override String get empty_online => 'Выберите провайдера и слушайте музыку.';
	@override String get empty_fm => 'Настройте частоту или добавьте пресет.';
	@override String get now_playing => 'Сейчас играет';
	@override String get queue => 'Очередь';
	@override String get live => 'ЭФИР';
	@override String get unknown_title => 'Без названия';
	@override String get unknown_artist => 'Неизвестный исполнитель';
	@override String get appearance => 'Оформление';
	@override String get theme => 'Тема';
	@override String get system => 'Системная';
	@override String get light => 'Светлая';
	@override String get dark => 'Тёмная';
	@override String get amoled_theme => 'Тема AMOLED';
	@override String get material_color => 'Динамический цвет';
	@override String get color_palette => 'Палитра';
	@override String get app_font => 'Шрифт';
	@override String get library_folders => 'Папки медиатеки';
	@override String get add_folder => 'Добавить папку';
	@override String get about => 'О приложении';
	@override String get version => 'Версия';
	@override String get onboarding_title1 => 'Ваша музыкальная библиотека';
	@override String get onboarding_subtitle1 => 'Сканируйте локальные папки и слушайте треки, альбомы и плейлисты офлайн.';
	@override String get onboarding_title2 => 'Радио и FM';
	@override String get onboarding_subtitle2 => 'Тысячи интернет-станций и FM-пресеты с живыми потоками.';
	@override String get onboarding_title3 => 'Онлайн-музыка';
	@override String get onboarding_subtitle3 => 'Бесплатные треки и плейлисты из Audius прямо в Wave.';
	@override String get onboarding_title4 => 'Настройка Wave';
	@override String get onboarding_subtitle4 => 'Выдайте разрешения и добавьте папки, где хранится музыка.';
	@override String get get_started => 'Начать';
	@override String get interface => 'Интерфейс';
	@override String get sound_devices => 'Звук и устройства';
	@override String get radio_and_fm => 'Радио и FM';
	@override String get excluded_folders => 'Исключённые папки';
	@override String get add_excluded_folder => 'Исключить папку';
	@override String get bind_stream => 'Привязать поток';
	@override String get bind_stream_hint => 'Найдите станцию в Radio Browser и привяжите поток к этой частоте.';
	@override String get fm_no_stream => 'К этому пресету не привязан поток. Привяжите станцию Radio Browser.';
	@override String get provider_audius => 'Audius';
	@override String get online_source_info => 'Бесплатный каталог музыки на базе Audius.';
	@override String get metered_warning_title => 'Мобильный интернет';
	@override String get metered_warning_body => 'Вы в сети с тарификацией. Стриминг может расходовать мобильный трафик.';
	@override String get play => 'Играть';
	@override String get pause => 'Пауза';
	@override String get next => 'Далее';
	@override String get previous => 'Назад';
	@override String get shuffle => 'Перемешать';
	@override String get repeat => 'Повтор';
	@override String get sleep_timer => 'Таймер сна';
	@override String get fm_unsupported => 'Аппаратное FM недоступно. По возможности будут использованы стримы.';
	@override String get fm_scan => 'Сканировать';
	@override String get fm_presets => 'Пресеты';
	@override String get no_internet => 'Нет интернета';
	@override String get back_online => 'Снова в сети';
	@override String get network_dns_error => 'Не удалось достучаться до сервера. Проверьте DNS или VPN.';
	@override String get network_timeout => 'Время ожидания истекло. Попробуйте ещё раз.';
	@override String get server_error => 'Ошибка сервера. Попробуйте позже.';
	@override String get error => 'Что-то пошло не так';
	@override String get color_palette_purple => 'Пурпурный';
	@override String get color_palette_violet => 'Фиолетовый';
	@override String get color_palette_indigo => 'Индиго';
	@override String get color_palette_blue => 'Синий';
	@override String get color_palette_azure => 'Лазурный';
	@override String get color_palette_cyan => 'Голубой';
	@override String get color_palette_teal => 'Бирюзовый';
	@override String get color_palette_green => 'Зелёный';
	@override String get color_palette_emerald => 'Изумрудный';
	@override String get color_palette_amber => 'Янтарный';
	@override String get color_palette_orange => 'Оранжевый';
	@override String get color_palette_coral => 'Коралловый';
	@override String get color_palette_red => 'Красный';
	@override String get color_palette_rose => 'Розовый';
	@override String get color_palette_pink => 'Розовый';
	@override String get color_palette_slate => 'Сланцевый';
	@override String get color_palette_charcoal => 'Угольный';
	@override String get color_palette_navy => 'Тёмно-синий';
	@override String get font_ubuntu => 'Ubuntu';
	@override String get font_system => 'Системный';
	@override String get font_dm_sans => 'DM Sans';
	@override String get font_figtree => 'Figtree';
	@override String get font_inter => 'Inter';
	@override String get font_manrope => 'Manrope';
	@override String get font_montserrat => 'Montserrat';
	@override String get font_nunito => 'Nunito';
	@override String get font_outfit => 'Outfit';
	@override String get font_poppins => 'Poppins';
	@override String get font_raleway => 'Raleway';
	@override String get font_rubik => 'Rubik';
	@override String get font_space_grotesk => 'Space Grotesk';
	@override String get add_custom_station => 'Добавить свою станцию';
	@override String get add_to_playlist => 'Добавить в плейлист';
	@override String get add_to_queue => 'Добавить в очередь';
	@override String get added_to_playlist => 'Добавлено в плейлист';
	@override String get album_sort => 'Сортировка альбомов';
	@override String get any => 'Любой';
	@override String get auto => 'Авто';
	@override String get cancel_timer => 'Отменить таймер';
	@override String get cannot_replay => 'Этот элемент нельзя воспроизвести снова';
	@override String get clear_history => 'Очистить историю';
	@override String get clear_history_message => 'Удалить всю историю прослушивания?';
	@override String get clear_library_index => 'Очистить индекс медиатеки';
	@override String get clear_library_index_message => 'Удалить все проиндексированные треки? Файлы не удаляются.';
	@override String get clear_queue => 'Очистить';
	@override String get close => 'Закрыть';
	@override String get codec_filter => 'Фильтр кодека';
	@override String get countries => 'Страны';
	@override String get crossfade => 'Плавный переход';
	@override String get data => 'Данные';
	@override String get default_tab => 'Вкладка по умолчанию';
	@override String get delete_playlist => 'Удалить плейлист';
	@override String get done => 'Готово';
	@override String get duck_on_focus_loss => 'Снижать громкость при прерываниях';
	@override String get earlier => 'Ранее';
	@override String get empty_favorite_stations => 'Избранных станций пока нет.';
	@override String get empty_folders => 'Папок медиатеки пока нет.';
	@override String get empty_history => 'Ничего не воспроизводилось.';
	@override String get empty_playlist => 'Плейлист пуст.';
	@override String get empty_playlists => 'Плейлистов пока нет.';
	@override String get empty_queue => 'Очередь пуста.';
	@override String get enter_frequency => 'Введите частоту';
	@override String get equalizer => 'Эквалайзер';
	@override String get equalizer_enable => 'Включить эквалайзер';
	@override String get equalizer_unavailable => 'Эквалайзер недоступен на этом устройстве.';
	@override String get field_required => 'Обязательное поле';
	@override String get fm_no_stations => 'Станции не найдены.';
	@override String get fm_rds => 'Показывать текст RDS';
	@override String get fm_region => 'Регион';
	@override String get fm_region_europe => 'Европа';
	@override String get fm_region_japan => 'Япония';
	@override String get fm_region_oirt => 'OIRT (Восточная Европа)';
	@override String get fm_region_usa => 'Америка';
	@override String get fm_scanning => 'Сканирование диапазона…';
	@override String get fm_step => 'Шаг настройки';
	@override String get fm_unavailable => 'FM-радио недоступно на этом устройстве.';
	@override String get gapless => 'Воспроизведение без пауз';
	@override String get genres => 'Жанры';
	@override String get grid_columns => 'Столбцов в сетке';
	@override String get go_to_album => 'Перейти к альбому';
	@override String get go_to_artist => 'Перейти к артисту';
	@override String get grant_permissions => 'Выдать разрешения';
	@override String get hide_broken_stations => 'Скрывать неработающие станции';
	@override String get history => 'История';
	@override String get invalid_frequency => 'Частота вне диапазона';
	@override String get invalid_url => 'Введите корректный http(s) URL';
	@override String get item => 'элемент';
	@override String get items => 'элементов';
	@override String get language => 'Язык';
	@override String get languages => 'Языки';
	@override String get licenses => 'Лицензии';
	@override String get license_app_summary => 'Собрано на открытом ПО. Нажмите на пакет, чтобы прочитать лицензию.';
	@override String get license_dependencies => 'Зависимости';
	@override String get license_packages => 'пакетов';
	@override String get project_github => 'Проект на GitHub';
	@override String get metered_warning => 'Предупреждать при мобильном интернете';
	@override String get min_bitrate => 'Минимальный битрейт';
	@override String get min_track_length => 'Минимальная длина трека';
	@override String get minutes_short => 'мин';
	@override String get more => 'Ещё';
	@override String get most_played => 'Чаще всего';
	@override String get navigate_back => 'Назад';
	@override String get new_playlist => 'Новый плейлист';
	@override String get no_results => 'Ничего не найдено';
	@override String get nothing_playing => 'Ничего не играет';
	@override String get off => 'Выкл.';
	@override String get open_homepage => 'Открыть сайт';
	@override String get open_link_failed => 'Не удалось открыть ссылку';
	@override String get overview => 'Обзор';
	@override String get pause_on_headset_unplug => 'Пауза при отключении наушников';
	@override String get permission_audio => 'Аудиофайлы';
	@override String get permission_notifications => 'Уведомления';
	@override String get play_next => 'Играть следующим';
	@override String get playback => 'Воспроизведение';
	@override String get playback_speed => 'Скорость воспроизведения';
	@override String get player_artwork_colors => 'Цвета из обложки';
	@override String get player_blur_background => 'Размытый фон плеера';
	@override String get playlist_name => 'Название плейлиста';
	@override String get radio_country => 'Страна радио';
	@override String get ready => 'Готово';
	@override String get recently_added => 'Недавно добавленные';
	@override String get recently_played => 'Недавно слушали';
	@override String get remove => 'Удалить';
	@override String get remove_folder => 'Удалить папку';
	@override String get remove_from_playlist => 'Удалить из плейлиста';
	@override String get rescan_library => 'Пересканировать медиатеку';
	@override String get reset_onboarding => 'Показать приветствие снова';
	@override String get resume_on_headset_connect => 'Продолжать при подключении наушников';
	@override String get save => 'Сохранить';
	@override String get save_preset => 'Сохранить пресет';
	@override String get scan_hint => 'Сканирование папок…';
	@override String get scanning => 'Сканирование';
	@override String get search_prompt => 'Ищите в медиатеке, радио и онлайн-музыке';
	@override String get seconds_short => 'с';
	@override String get see_all => 'Все';
	@override String get seek_down => 'Поиск вниз';
	@override String get seek_up => 'Поиск вверх';
	@override String get skip => 'Пропустить';
	@override String get skip_silence => 'Пропускать тишину';
	@override String get sort => 'Сортировка';
	@override String get sort_album => 'Альбом';
	@override String get sort_artist => 'Артист';
	@override String get sort_date_added => 'Дата добавления';
	@override String get sort_duration => 'Длительность';
	@override String get sort_play_count => 'Число прослушиваний';
	@override String get sort_title => 'Название';
	@override String get station_added => 'Станция добавлена';
	@override String get station_details => 'О станции';
	@override String get station_name => 'Название станции';
	@override String get stop => 'Стоп';
	@override String get stream_url => 'URL потока';
	@override String get this_week => 'На этой неделе';
	@override String get time_remaining => 'Осталось';
	@override String get today => 'Сегодня';
	@override String get toggle_favorite => 'В избранное / убрать';
	@override String get top_stations => 'Топ станций';
	@override String get top_tracks => 'Топ треков';
	@override String get track_sort => 'Сортировка треков';
	@override String get yesterday => 'Вчера';
	@override String get grid => 'Сетка';
	@override String get list => 'Список';
	@override String get library_view_mode => 'Вид медиатеки';
	@override String get europe => 'Европа (87.5–108)';
	@override String get japan => 'Япония (76–90)';
	@override String get unknown_album => 'Неизвестный альбом';
	@override String get unknown_genre => 'Неизвестный жанр';
	@override String get wave_playback_channel => 'Воспроизведение Wave';
	@override String get unit_hz => 'Гц';
	@override String get unit_mhz => 'МГц';
	@override String get unit_khz => 'кГц';
	@override String get unit_kbps => 'кбит/с';
	@override String get step_up => 'Шаг вверх';
	@override String get step_down => 'Шаг вниз';
	@override String times_played({required Object count}) => '×${count}';
	@override String version_short({required Object version}) => 'v${version}';
	@override String queue_count({required Object count}) => 'Очередь (${count})';
	@override String minutes_value({required Object m}) => '${m} мин';
	@override String time_remaining_value({required Object time}) => 'Осталось: ${time}';
	@override String bind_stream_at({required Object mhz}) => 'Привязка потока · ${mhz} МГц';
	@override String get meta_separator => ' · ';
	@override String tracks_count({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		zero: '${count} треков',
		one: '${count} трек',
		few: '${count} трека',
		many: '${count} треков',
		other: '${count} трека',
	);
}

/// The flat map containing all translations for locale <ru-RU>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsRuRu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app_name' => 'Wave',
			'library' => 'Медиатека',
			'radio' => 'Радио',
			'online' => 'Онлайн',
			'settings' => 'Настройки',
			'settings_full' => 'Настройки',
			'tracks' => 'Треки',
			'albums' => 'Альбомы',
			'artists' => 'Артисты',
			'folders' => 'Папки',
			'playlists' => 'Плейлисты',
			'internet' => 'Интернет',
			'fm' => 'FM',
			'top' => 'Топ',
			'nearby' => 'Рядом',
			'tags' => 'Теги',
			'favorites' => 'Избранное',
			'trending' => 'В тренде',
			'search' => 'Поиск',
			'search_hint' => 'Поиск…',
			'retry' => 'Повторить',
			'cancel' => 'Отмена',
			'confirm' => 'Подтвердить',
			'empty_library' => 'Музыки пока нет. Добавьте папки в настройках.',
			'empty_radio' => 'Станций пока нет. Найдите или откройте Топ.',
			'empty_online' => 'Выберите провайдера и слушайте музыку.',
			'empty_fm' => 'Настройте частоту или добавьте пресет.',
			'now_playing' => 'Сейчас играет',
			'queue' => 'Очередь',
			'live' => 'ЭФИР',
			'unknown_title' => 'Без названия',
			'unknown_artist' => 'Неизвестный исполнитель',
			'appearance' => 'Оформление',
			'theme' => 'Тема',
			'system' => 'Системная',
			'light' => 'Светлая',
			'dark' => 'Тёмная',
			'amoled_theme' => 'Тема AMOLED',
			'material_color' => 'Динамический цвет',
			'color_palette' => 'Палитра',
			'app_font' => 'Шрифт',
			'library_folders' => 'Папки медиатеки',
			'add_folder' => 'Добавить папку',
			'about' => 'О приложении',
			'version' => 'Версия',
			'onboarding_title1' => 'Ваша музыкальная библиотека',
			'onboarding_subtitle1' => 'Сканируйте локальные папки и слушайте треки, альбомы и плейлисты офлайн.',
			'onboarding_title2' => 'Радио и FM',
			'onboarding_subtitle2' => 'Тысячи интернет-станций и FM-пресеты с живыми потоками.',
			'onboarding_title3' => 'Онлайн-музыка',
			'onboarding_subtitle3' => 'Бесплатные треки и плейлисты из Audius прямо в Wave.',
			'onboarding_title4' => 'Настройка Wave',
			'onboarding_subtitle4' => 'Выдайте разрешения и добавьте папки, где хранится музыка.',
			'get_started' => 'Начать',
			'interface' => 'Интерфейс',
			'sound_devices' => 'Звук и устройства',
			'radio_and_fm' => 'Радио и FM',
			'excluded_folders' => 'Исключённые папки',
			'add_excluded_folder' => 'Исключить папку',
			'bind_stream' => 'Привязать поток',
			'bind_stream_hint' => 'Найдите станцию в Radio Browser и привяжите поток к этой частоте.',
			'fm_no_stream' => 'К этому пресету не привязан поток. Привяжите станцию Radio Browser.',
			'provider_audius' => 'Audius',
			'online_source_info' => 'Бесплатный каталог музыки на базе Audius.',
			'metered_warning_title' => 'Мобильный интернет',
			'metered_warning_body' => 'Вы в сети с тарификацией. Стриминг может расходовать мобильный трафик.',
			'play' => 'Играть',
			'pause' => 'Пауза',
			'next' => 'Далее',
			'previous' => 'Назад',
			'shuffle' => 'Перемешать',
			'repeat' => 'Повтор',
			'sleep_timer' => 'Таймер сна',
			'fm_unsupported' => 'Аппаратное FM недоступно. По возможности будут использованы стримы.',
			'fm_scan' => 'Сканировать',
			'fm_presets' => 'Пресеты',
			'no_internet' => 'Нет интернета',
			'back_online' => 'Снова в сети',
			'network_dns_error' => 'Не удалось достучаться до сервера. Проверьте DNS или VPN.',
			'network_timeout' => 'Время ожидания истекло. Попробуйте ещё раз.',
			'server_error' => 'Ошибка сервера. Попробуйте позже.',
			'error' => 'Что-то пошло не так',
			'color_palette_purple' => 'Пурпурный',
			'color_palette_violet' => 'Фиолетовый',
			'color_palette_indigo' => 'Индиго',
			'color_palette_blue' => 'Синий',
			'color_palette_azure' => 'Лазурный',
			'color_palette_cyan' => 'Голубой',
			'color_palette_teal' => 'Бирюзовый',
			'color_palette_green' => 'Зелёный',
			'color_palette_emerald' => 'Изумрудный',
			'color_palette_amber' => 'Янтарный',
			'color_palette_orange' => 'Оранжевый',
			'color_palette_coral' => 'Коралловый',
			'color_palette_red' => 'Красный',
			'color_palette_rose' => 'Розовый',
			'color_palette_pink' => 'Розовый',
			'color_palette_slate' => 'Сланцевый',
			'color_palette_charcoal' => 'Угольный',
			'color_palette_navy' => 'Тёмно-синий',
			'font_ubuntu' => 'Ubuntu',
			'font_system' => 'Системный',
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
			'add_custom_station' => 'Добавить свою станцию',
			'add_to_playlist' => 'Добавить в плейлист',
			'add_to_queue' => 'Добавить в очередь',
			'added_to_playlist' => 'Добавлено в плейлист',
			'album_sort' => 'Сортировка альбомов',
			'any' => 'Любой',
			'auto' => 'Авто',
			'cancel_timer' => 'Отменить таймер',
			'cannot_replay' => 'Этот элемент нельзя воспроизвести снова',
			'clear_history' => 'Очистить историю',
			'clear_history_message' => 'Удалить всю историю прослушивания?',
			'clear_library_index' => 'Очистить индекс медиатеки',
			'clear_library_index_message' => 'Удалить все проиндексированные треки? Файлы не удаляются.',
			'clear_queue' => 'Очистить',
			'close' => 'Закрыть',
			'codec_filter' => 'Фильтр кодека',
			'countries' => 'Страны',
			'crossfade' => 'Плавный переход',
			'data' => 'Данные',
			'default_tab' => 'Вкладка по умолчанию',
			'delete_playlist' => 'Удалить плейлист',
			'done' => 'Готово',
			'duck_on_focus_loss' => 'Снижать громкость при прерываниях',
			'earlier' => 'Ранее',
			'empty_favorite_stations' => 'Избранных станций пока нет.',
			'empty_folders' => 'Папок медиатеки пока нет.',
			'empty_history' => 'Ничего не воспроизводилось.',
			'empty_playlist' => 'Плейлист пуст.',
			'empty_playlists' => 'Плейлистов пока нет.',
			'empty_queue' => 'Очередь пуста.',
			'enter_frequency' => 'Введите частоту',
			'equalizer' => 'Эквалайзер',
			'equalizer_enable' => 'Включить эквалайзер',
			'equalizer_unavailable' => 'Эквалайзер недоступен на этом устройстве.',
			'field_required' => 'Обязательное поле',
			'fm_no_stations' => 'Станции не найдены.',
			'fm_rds' => 'Показывать текст RDS',
			'fm_region' => 'Регион',
			'fm_region_europe' => 'Европа',
			'fm_region_japan' => 'Япония',
			'fm_region_oirt' => 'OIRT (Восточная Европа)',
			'fm_region_usa' => 'Америка',
			'fm_scanning' => 'Сканирование диапазона…',
			'fm_step' => 'Шаг настройки',
			'fm_unavailable' => 'FM-радио недоступно на этом устройстве.',
			'gapless' => 'Воспроизведение без пауз',
			'genres' => 'Жанры',
			'grid_columns' => 'Столбцов в сетке',
			'go_to_album' => 'Перейти к альбому',
			'go_to_artist' => 'Перейти к артисту',
			'grant_permissions' => 'Выдать разрешения',
			'hide_broken_stations' => 'Скрывать неработающие станции',
			'history' => 'История',
			'invalid_frequency' => 'Частота вне диапазона',
			'invalid_url' => 'Введите корректный http(s) URL',
			'item' => 'элемент',
			'items' => 'элементов',
			'language' => 'Язык',
			'languages' => 'Языки',
			'licenses' => 'Лицензии',
			'license_app_summary' => 'Собрано на открытом ПО. Нажмите на пакет, чтобы прочитать лицензию.',
			'license_dependencies' => 'Зависимости',
			'license_packages' => 'пакетов',
			'project_github' => 'Проект на GitHub',
			'metered_warning' => 'Предупреждать при мобильном интернете',
			'min_bitrate' => 'Минимальный битрейт',
			'min_track_length' => 'Минимальная длина трека',
			'minutes_short' => 'мин',
			'more' => 'Ещё',
			'most_played' => 'Чаще всего',
			'navigate_back' => 'Назад',
			'new_playlist' => 'Новый плейлист',
			'no_results' => 'Ничего не найдено',
			'nothing_playing' => 'Ничего не играет',
			'off' => 'Выкл.',
			'open_homepage' => 'Открыть сайт',
			'open_link_failed' => 'Не удалось открыть ссылку',
			'overview' => 'Обзор',
			'pause_on_headset_unplug' => 'Пауза при отключении наушников',
			'permission_audio' => 'Аудиофайлы',
			'permission_notifications' => 'Уведомления',
			'play_next' => 'Играть следующим',
			'playback' => 'Воспроизведение',
			'playback_speed' => 'Скорость воспроизведения',
			'player_artwork_colors' => 'Цвета из обложки',
			'player_blur_background' => 'Размытый фон плеера',
			'playlist_name' => 'Название плейлиста',
			'radio_country' => 'Страна радио',
			'ready' => 'Готово',
			'recently_added' => 'Недавно добавленные',
			'recently_played' => 'Недавно слушали',
			'remove' => 'Удалить',
			'remove_folder' => 'Удалить папку',
			'remove_from_playlist' => 'Удалить из плейлиста',
			'rescan_library' => 'Пересканировать медиатеку',
			'reset_onboarding' => 'Показать приветствие снова',
			'resume_on_headset_connect' => 'Продолжать при подключении наушников',
			'save' => 'Сохранить',
			'save_preset' => 'Сохранить пресет',
			'scan_hint' => 'Сканирование папок…',
			'scanning' => 'Сканирование',
			'search_prompt' => 'Ищите в медиатеке, радио и онлайн-музыке',
			'seconds_short' => 'с',
			'see_all' => 'Все',
			'seek_down' => 'Поиск вниз',
			'seek_up' => 'Поиск вверх',
			'skip' => 'Пропустить',
			'skip_silence' => 'Пропускать тишину',
			'sort' => 'Сортировка',
			'sort_album' => 'Альбом',
			'sort_artist' => 'Артист',
			'sort_date_added' => 'Дата добавления',
			'sort_duration' => 'Длительность',
			'sort_play_count' => 'Число прослушиваний',
			'sort_title' => 'Название',
			'station_added' => 'Станция добавлена',
			'station_details' => 'О станции',
			'station_name' => 'Название станции',
			'stop' => 'Стоп',
			'stream_url' => 'URL потока',
			'this_week' => 'На этой неделе',
			'time_remaining' => 'Осталось',
			'today' => 'Сегодня',
			'toggle_favorite' => 'В избранное / убрать',
			'top_stations' => 'Топ станций',
			'top_tracks' => 'Топ треков',
			'track_sort' => 'Сортировка треков',
			'yesterday' => 'Вчера',
			'grid' => 'Сетка',
			'list' => 'Список',
			'library_view_mode' => 'Вид медиатеки',
			'europe' => 'Европа (87.5–108)',
			'japan' => 'Япония (76–90)',
			'unknown_album' => 'Неизвестный альбом',
			'unknown_genre' => 'Неизвестный жанр',
			'wave_playback_channel' => 'Воспроизведение Wave',
			'unit_hz' => 'Гц',
			'unit_mhz' => 'МГц',
			'unit_khz' => 'кГц',
			'unit_kbps' => 'кбит/с',
			'step_up' => 'Шаг вверх',
			'step_down' => 'Шаг вниз',
			'times_played' => ({required Object count}) => '×${count}',
			'version_short' => ({required Object version}) => 'v${version}',
			'queue_count' => ({required Object count}) => 'Очередь (${count})',
			'minutes_value' => ({required Object m}) => '${m} мин',
			'time_remaining_value' => ({required Object time}) => 'Осталось: ${time}',
			'bind_stream_at' => ({required Object mhz}) => 'Привязка потока · ${mhz} МГц',
			'meta_separator' => ' · ',
			'tracks_count' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, zero: '${count} треков', one: '${count} трек', few: '${count} трека', many: '${count} треков', other: '${count} трека', ), 
			_ => null,
		};
	}
}

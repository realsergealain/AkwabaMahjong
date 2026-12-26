extends CanvasLayer
## Publicité récompensée (Google AdMob). Le jeu n'appelle que `await show_rewarded()` :
## vrai si la publicité a été regardée jusqu'au bout.
##
## Sur téléphone : vraies publicités AdMob dans la version publique (option d'export
## « pubs_reelles »), publicités de test de Google dans toutes les autres. Sur PC : une fausse publicité, pour tester le jeu.

signal _finished(rewarded: bool)
signal _load_ended

enum { IDLE, LOADING, READY }

const UI := preload("res://scripts/ui.gd")
const Config := preload("res://scripts/config.gd")
const GOOGLE_TEST_UNIT := "ca-app-pub-3940256099942544/5224354917"
const LOAD_TIMEOUT := 10.0
const EXPIRES_AFTER_MS := 50 * 60 * 1000   # une publicité chargée est valable une heure
const TEST_SECONDS := 5

var showing := false

var _mobile := OS.get_name() == "Android"
var _started := false      # module initialisé
var _asking := false       # demande de consentement en cours
var _state := IDLE
var _ad: RewardedAd
var _loaded_at := 0
var _earned := false
var _load_callback: RewardedAdLoadCallback
var _reward_listener: OnUserEarnedRewardListener
var _init_listener: OnInitializationCompleteListener


func _init() -> void:
	layer = 20


func _ready() -> void:
	if _mobile:
		_prepare()


func using_test_ads() -> bool:
	return Config.AD_UNIT_ANDROID == "" or not OS.has_feature("pubs_reelles")


func show_rewarded() -> bool:
	if showing:
		return false
	showing = true
	var rewarded := false
	if _mobile:
		rewarded = await _show_admob()
	else:
		rewarded = await _show_fake()
	showing = false
	return rewarded


# ---------- Consentement (obligatoire en Europe), puis démarrage ----------

func _prepare() -> void:
	if _started:
		_load_ad()
		return
	if _asking:
		return
	_asking = true
	UserMessagingPlatform.consent_information.update(ConsentRequestParameters.new(), _on_consent_info, _on_consent_error)


func _on_consent_info() -> void:
	var info := UserMessagingPlatform.consent_information
	if info.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED and info.get_is_consent_form_available():
		UserMessagingPlatform.load_consent_form(
			func(form: ConsentForm) -> void: form.show(func(_error: FormError) -> void: _consent_done()),
			_on_consent_error)
	else:
		_consent_done()


func _on_consent_error(error: FormError) -> void:
	print("[Pub] consentement : ", error.message if error else "erreur inconnue")
	_consent_done()


func _consent_done() -> void:
	_asking = false
	var status := UserMessagingPlatform.consent_information.get_consent_status()
	if not using_test_ads() and not may_request(status, seems_european(Time.get_time_zone_from_system().name, OS.get_locale())):
		print("[Pub] pas de publicité sans réponse au consentement (statut %d)" % status)
		_load_ended.emit()
		return
	var request := RequestConfiguration.new()
	request.max_ad_content_rating = RequestConfiguration.MAX_AD_CONTENT_RATING_PG
	if Config.FOR_CHILDREN:
		request.max_ad_content_rating = RequestConfiguration.MAX_AD_CONTENT_RATING_G
		request.tag_for_child_directed_treatment = RequestConfiguration.TagForChildDirectedTreatment.TRUE
	MobileAds.set_request_configuration(request)
	_init_listener = OnInitializationCompleteListener.new()
	_init_listener.on_initialization_complete = func(_status: InitializationStatus) -> void:
		_started = true
		_load_ad()
	MobileAds.initialize(_init_listener)


## Consentement donné ou non nécessaire : oui. Refus de répondre : non. Statut inconnu (hors
## connexion, ou message absent d'AdMob) : seulement hors d'Europe, où il n'est pas exigé.
static func may_request(status: int, european: bool) -> bool:
	match status:
		ConsentInformation.ConsentStatus.NOT_REQUIRED, ConsentInformation.ConsentStatus.OBTAINED:
			return true
		ConsentInformation.ConsentStatus.UNKNOWN:
			return not european
	return false


## Le fuseau horaire décide, car beaucoup de téléphones africains sont réglés sur « français (France) ».
## La Côte d'Ivoire et le Royaume-Uni partagent GMT : la langue du téléphone les départage.
static func seems_european(zone: String, locale: String) -> bool:
	if zone in ["CET", "CEST", "EET", "EEST", "WET", "WEST", "BST", "IST"] or zone.begins_with("Europe/"):
		return true
	return locale.replace("-", "_").get_slice("_", locale.replace("-", "_").get_slice_count("_") - 1) in ["GB", "IE", "PT", "IS"]


## Vrai si la loi impose un bouton pour revenir sur son choix de confidentialité.
func needs_privacy_button() -> bool:
	return _mobile and UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED


func open_privacy_options() -> void:
	UserMessagingPlatform.show_privacy_options_form()


# ---------- Chargement et affichage ----------

func _load_ad() -> void:
	if _state != IDLE:
		return
	_state = LOADING
	_load_callback = RewardedAdLoadCallback.new()
	_load_callback.on_ad_loaded = func(ad: RewardedAd) -> void:
		_ad = ad
		_state = READY
		_loaded_at = Time.get_ticks_msec()
		print("[Pub] prête")
		_load_ended.emit()
	_load_callback.on_ad_failed_to_load = func(error: LoadAdError) -> void:
		_state = IDLE
		print("[Pub] échec du chargement : ", error.message)
		_load_ended.emit()
	var unit := GOOGLE_TEST_UNIT if using_test_ads() else Config.AD_UNIT_ANDROID
	RewardedAdLoader.new().load(unit, AdRequest.new(), _load_callback)


func _drop_ad() -> void:
	if _ad:
		_ad.destroy()
	_ad = null
	_state = IDLE


func _show_admob() -> bool:
	if _state == READY and Time.get_ticks_msec() - _loaded_at > EXPIRES_AFTER_MS:
		_drop_ad()
	if _state != READY:
		await _wait_for_ad()
	if _state != READY:
		await _message("Aucune publicité disponible.\nVérifie ta connexion et réessaie.")
		return false
	_earned = false
	_reward_listener = OnUserEarnedRewardListener.new()
	_reward_listener.on_user_earned_reward = func(_item: RewardedItem) -> void: _earned = true
	_ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func() -> void: _finished.emit(true)
	_ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(error: AdError) -> void:
		print("[Pub] échec de l'affichage : ", error.message)
		_finished.emit(false)
	_ad.show(_reward_listener)
	var shown: bool = await _finished
	# La récompense peut être signalée juste après la fermeture.
	if shown and not _earned:
		await get_tree().create_timer(0.3).timeout
	_drop_ad()
	_load_ad()
	return _earned


func _wait_for_ad() -> void:
	var screen := _screen("Chargement de la publicité…")
	var timer := get_tree().create_timer(LOAD_TIMEOUT)
	timer.timeout.connect(_load_ended.emit)
	_prepare()
	await _load_ended
	timer.timeout.disconnect(_load_ended.emit)
	screen.queue_free()


func _message(text: String) -> void:
	var screen := _screen(text)
	await get_tree().create_timer(2.4).timeout
	screen.queue_free()


func _screen(text: String) -> ColorRect:
	var root := ColorRect.new()
	root.color = Color(0.02, 0.1, 0.07, 0.94)
	root.size = get_viewport().get_visible_rect().size
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	var l := UI.label(text, 46)
	UI.put(l, Vector2(0, root.size.y / 2.0 - 100), Vector2(root.size.x, 200))
	root.add_child(l)
	return root


# ---------- Fausse publicité (PC uniquement) ----------

func _show_fake() -> bool:
	var root := _screen("")
	root.color = Color("101820")
	var size := root.size
	var mid := size / 2.0
	var logo := UI.image("logo", Vector2(760, 322))
	logo.position = Vector2(mid.x - 380, mid.y - 470)
	root.add_child(logo)
	var title := UI.label("PUBLICITÉ DE TEST", 62, UI.GOLD)
	UI.put(title, Vector2(0, mid.y - 60), Vector2(size.x, 90))
	root.add_child(title)
	var count := UI.label("", 44)
	UI.put(count, Vector2(0, mid.y + 50), Vector2(size.x, 70))
	root.add_child(count)
	var quit := UI.button("btn_close", Vector2(136, 142), func() -> void: _finished.emit(false))
	quit.position = Vector2(size.x - 170, 90)
	root.add_child(quit)
	var tw := root.create_tween()
	for s in range(TEST_SECONDS, 0, -1):
		tw.tween_callback(func() -> void: count.text = "Récompense dans %d s" % s)
		tw.tween_interval(1.0)
	tw.tween_callback(func() -> void: _finished.emit(true))
	var rewarded: bool = await _finished
	root.queue_free()
	return rewarded

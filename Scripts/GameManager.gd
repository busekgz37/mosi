# Autoload

extends Node2D

signal marullar_tamam

var score : int = 0 
var toplam_marul : int = 0 


func bolumu_baslat(marul_sayisi : int):
	score = 0
	toplam_marul = marul_sayisi


func add_score():
	score += 1
	if hepsi_toplandi():
		marullar_tamam.emit()

func hepsi_toplandi() -> bool:
	return score >= toplam_marul

func kalan_marul() -> int:
	return maxi(toplam_marul - score, 0)

func load_next_level(next_scene : PackedScene):
	get_tree().change_scene_to_packed(next_scene)

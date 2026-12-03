require "luascript/script/game/gamemodel/report/battleReportVo"
require "luascript/script/game/gamemodel/report/scoutReportVo"
require "luascript/script/game/gamemodel/report/returnReportVo"

reportVoApi={
	battleReport=nil,
	scoutReport=nil,
	returnReport=nil,
}

function reportVoApi:getReport(rid)
	--if type==1 then
		if self.battleReport then
			for k,v in pairs(self.battleReport) do
				if v.rid==rid then
					return v
				end
			end
		end
	--elseif type==2 then
		if self.scoutReport then
			for k,v in pairs(self.scoutReport) do
				if v.rid==rid then
					return v
				end
			end
		end
	--elseif type==3 then
		if self.returnReport then
			for k,v in pairs(self.returnReport) do
				if v.rid==rid then
					return v
				end
			end
		end
		--end
	return nil
end

function reportVoApi:addReport(type,data)
	if data then
		local resource={}
		local helpDefender=""
		if data.resource then
			resource=data.resource
		end
		if data.helpDefender then
			helpDefender=data.helpDefender
		end
		if type==1 then
			if self.battleReport==nil then
				self.battleReport={}
			end
			local award={}
			local lostShip={}
			local credit=0
			if data.award then
				award=data.award
			end
			if data.lostShip then
				lostShip=data.lostShip
			end
			if data.credit then
				credit=data.credit
			end
			
			if award and data.islandType and data.islandType~=7 and data.islandType~=8 then
				for k,v in pairs(award) do
					if v and v.id and v.name then
						if v.id==20 then
							local evo=emailVoApi:getEmailByEid(2,data.rid)
							if evo and evo.isRead==0 then
								-- chatVoApi:sendSystemMessage(getlocal("chatSystemMessage4",{playerVoApi:getPlayerName(),v.name}))
        						local pid="p"..v.id
        						local prop=propCfg[pid]
        						local nameData={key=prop.name,param={}}
								local message={key="chatSystemMessage4",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameData}}
                				chatVoApi:sendSystemMessage(message)
							end
						end
					end
				end
			end
            
	        local vo = battleReportVo:new()
	        vo:initWithData(data.rid,data.type,data.islandType,data.attacker,data.defender,data.place,data.level,data.time,data.islandOwner,data.isVictory,award,resource,lostShip,credit,helpDefender,data.report,data.attackerPlace,data.accessory,data.aLandform,data.dLandform,data.acaward,data.rp,data.hero,data.cityBoom,data.fromWay,data.superEquip,data.goldMineLv,data.disappearTime,data.pic,data.rebel,data.battleRichLevel,data.domainType,data.domainBuildDura,data.plane,data.aitroops,data.airship,data.gatherDamageId)
	        if data.heroTrialData then--添加名将寻访战报数据
		        vo:initWithData2(data.heroTrialData)
		    end
		    vo:initWithData3(data.armor,data.alienWeapon,data.dmginfo,data.helpDefenderInfo,data.bdrate,data.badge,data.invader,data.omegaBoss,data.zjgxS20LoseRate,data.ylbdMonster,data.warLandBoom)
	        table.insert(self.battleReport,vo)
			return vo
		elseif type==2 then
			if self.scoutReport==nil then
				self.scoutReport={}
			end
			local defendShip={}
			if data.defendShip then
				defendShip=data.defendShip
			end
            
	        local vo = scoutReportVo:new()
	        vo:initWithData(data.rid,data.type,data.islandType,data.defender,data.place,data.level,data.time,data.islandOwner,resource,defendShip,helpDefender,data.allianceName,data.landform,data.richLevel,data.cityBoom,data.goldMineLv,data.disappearTime,data.rebel)
	        table.insert(self.scoutReport,vo)
			return vo
		elseif type==3 then
			if self.returnReport==nil then
				self.returnReport={}
			end
	        local vo = returnReportVo:new()
	        vo:initWithData(data.rid,data.type,data.returnType,data.islandType,tostring(data.name),data.place,data.level,data.allianceName,data.richLevel,data.goldMineLv,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,data.rebel)
	        table.insert(self.returnReport,vo)
			return vo
		elseif type==4 then
			if self.returnReport==nil then
				self.returnReport={}
			end
	        local vo = returnReportVo:new()
	        vo:initWithData(data.rid,data.type,data.returnType,data.islandType,tostring(data.name),data.place,data.level,data.allianceName,data.richLevel,data.goldMineLv,data.time,data.fleetload,data.resource,data.cityBoom,nil,nil,nil,nil,nil,nil,nil,data.rebel)
	        table.insert(self.returnReport,vo)
			return vo
		elseif type==5 or type==6 then
			local defendShip={}
			if data.defendShip then
				defendShip=data.defendShip
			end
			if self.returnReport==nil then
				self.returnReport={}
			end
	        local vo = returnReportVo:new()
	        vo:initWithData(data.rid,data.type,data.returnType,data.islandType,tostring(data.name),data.place,data.level,data.allianceName,data.richLevel,data.goldMineLv,data.time,data.fleetload,data.resource,nil,data.power,data.glory,data.searchtype,data.leftTime,data.curRes,data.isHasFleet,defendShip,data.rebel)
	        table.insert(self.returnReport,vo)
			return vo
		elseif type==9 or type==10 then
			if self.returnReport==nil then
				self.returnReport={}
			end
	        local vo = returnReportVo:new()
	        vo:initWithData(data.rid,data.type,data.returnType,data.islandType,tostring(data.name),data.place,data.level,data.allianceName,nil,nil,data.time,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,data.rebel,data.award)
	        table.insert(self.returnReport,vo)
	        return vo
		end
	end
	return nil
end

function reportVoApi:deleteReport(rid)
	--if type==1 then
		if self.battleReport then
			for k,v in pairs(self.battleReport) do
				if v.rid==rid then
					table.remove(self.battleReport,k)
				end
			end
		end
	--elseif type==2 then
		if self.scoutReport then
			for k,v in pairs(self.scoutReport) do
				if v.rid==rid then
					table.remove(self.scoutReport,k)
				end
			end
		end
	--elseif type==3 then
		if self.returnReport then
			for k,v in pairs(self.returnReport) do
				if v.rid==rid then
					table.remove(self.returnReport,k)
				end
			end
		end
		--end
end

function reportVoApi:deleteAll()
	if self.battleReport~=nil then
		for k,v in pairs(self.battleReport) do
			v=nil
		end
		self.battleReport=nil
	end
	self.battleReport={}
	if self.scoutReport~=nil then
		for k,v in pairs(self.scoutReport) do
			v=nil
		end
		self.scoutReport=nil
	end
	self.scoutReport={}
	if self.returnReport~=nil then
		for k,v in pairs(self.returnReport) do
			v=nil
		end
		self.returnReport=nil
	end
	self.returnReport={}
end

function reportVoApi:formatReportData(report)
	local islandType=6
	local attacker=""
	local defender=""
	local attackerAllianceName=""
	local defenderAllianceName=""
	local helpDefender=""
	local helpDefenderAllianceName=""
	local hasHelpDefender=false
	local aLandform=""
	local dLandform=""
	local landform=""
	local richLevel=0
	local cityBoom = 0 -- Ä¿±êµÄ·±ÈÙ¶È
	local fromWay = 0 -- Ä¿±ê×ø±ê»ñµÃ·½Ê½
	if report and SizeOfTable(report)>0 and report.type then
		local rtype=report.type
		islandType=report.islandType
		if report.aLandform and report.aLandform>0 then
			aLandform=getlocal("world_ground_name_"..report.aLandform)
		end
		if report.dLandform and report.dLandform>0 then
			if report.dLandform == 100 then ----入侵军的地形同玩家地形，港口
				dLandform=getlocal("world_ground_name_6")
			elseif report.dLandform == 103 or report.dLandform == G_landType_acYlbd or report.dLandform == G_landType_YbtzMonster or report.dLandform == G_landType_YbtzBoss then -- 欧米伽小队 || 银龙部队
				dLandform=aLandform
			else
				dLandform=getlocal("world_ground_name_"..report.dLandform)
			end
		end
		if report.landform and report.landform>0 then
			landform=getlocal("world_ground_name_"..report.landform)
		end
		if report.cityBoom and report.cityBoom~="" then
			cityBoom = report.cityBoom
		end
		if report.fromWay and report.fromWay~="" then
			fromWay = report.fromWay
		end
		if rtype==1 then
			if report.attacker then
				attacker=report.attacker.name
				attackerAllianceName=report.attacker.allianceName
				if attackerAllianceName and attackerAllianceName~="" then
					attacker=attacker..getlocal("report_content_alliance",{attackerAllianceName})
				end
			end
			if report.defender then
				defender=report.defender.name
				defenderAllianceName=report.defender.allianceName
				if defenderAllianceName and defenderAllianceName~="" then
					defender=defender..getlocal("report_content_alliance",{defenderAllianceName})
				end
			end
			if report.helpDefender and report.helpDefender~="" then
				helpDefender=report.helpDefender
				helpDefenderAllianceName=report.defender.allianceName
				if helpDefenderAllianceName and helpDefenderAllianceName~="" then
					helpDefender=helpDefender..getlocal("report_content_alliance",{helpDefenderAllianceName})
				end
				hasHelpDefender=true
			end
		elseif rtype==2 then
			if report.defender then
				defender=report.defender.name
				defenderAllianceName=report.defender.allianceName
				if defenderAllianceName and defenderAllianceName~="" then
					defender=defender..getlocal("report_content_alliance",{defenderAllianceName})
				end
			end
			if report.helpDefender and report.helpDefender~="" then
				helpDefender=report.helpDefender
				helpDefenderAllianceName=report.defender.allianceName
				if helpDefenderAllianceName and helpDefenderAllianceName~="" then
					helpDefender=helpDefender..getlocal("report_content_alliance",{helpDefenderAllianceName})
				end
				hasHelpDefender=true
			end
			if report.richLevel and report.richLevel>0 then
				richLevel=report.richLevel
			end
		elseif rtype==4 then
			if report.boom then
				boom=report.boom
			end
		end
	end
	return islandType,attacker,defender,attackerAllianceName,defenderAllianceName,helpDefender,helpDefenderAllianceName,hasHelpDefender,aLandform,dLandform,landform,richLevel,cityBoom,fromWay
end

function reportVoApi:getReportContent(report,chatSender)
	local content={}
	local color={}
	local msgStr1=""
	local msgStr2=""
	local msgStr3=""
	local msgStr4=""
	local msgStr5=""
	local msgStr6=""
	local boomStr = "" -- ·±ÈÙ¶È
	local fromStr = "" -- Ä¿±ê×ø±êµÄ»ñÈ¡·½Ê½
	local islandType,attacker,defender,attackerAllianceName,defenderAllianceName,helpDefender,helpDefenderAllianceName,hasHelpDefender,aLandform,dLandform,landform,richLevel,cityBoom,fromWay=self:formatReportData(report)
	if report and SizeOfTable(report)>0 and report.type then
		local rtype=report.type
		if rtype==2 then
			if islandType==7 then
				local rebelData=report.rebel or {}
				local rebelLv=rebelData.rebelLv or 0
				local rebelID=rebelData.rebelID or 0
				local expireTs=rebelData.expireTs or 0
				local leftTime=expireTs-report.time
				local target=G_getIslandName(islandType,nil,rebelLv,rebelID)
				local terrainStr
				msgStr1=getlocal("scout_content_player",{target,report.place.x,report.place.y})
				if landform and landform~="" then
					terrainStr=getlocal("scout_content_terrain",{landform})
				end
				msgStr2=getlocal("scout_content_time",{emailVoApi:getTimeStr(report.time)})
				msgStr3=getlocal("email_report_rebel_scout_flee",{GetTimeStr(leftTime)})
				content={{msgStr1,G_ColorWhite}}
				if terrainStr then
					table.insert(content,{terrainStr,G_ColorWhite})
				end
				table.insert(content,{msgStr2,G_ColorWhite})
				table.insert(content,{msgStr3,G_ColorYellowPro})
			else
				local defenderStr
				local terrainStr
				local richMineStr
				local mineStateStr
				local stateColor=G_ColorWhite
				if islandType==6 then
					if hasHelpDefender==true then
						defenderStr=getlocal("fight_content_fight_type_8_1",{helpDefender})
					else
						defenderStr=getlocal("fight_content_fight_type_8_2")
					end
					msgStr1=getlocal("scout_content_player",{defender,report.place.x,report.place.y})
					if landform and landform~="" then
						terrainStr=getlocal("scout_content_terrain",{landform})
					end
					if cityBoom and cityBoom~="" then
						boomStr = getlocal("player_boom_name")..":"..cityBoom
					end
				elseif islandType<6 then
					if report.islandOwner>0 then
						defenderStr=getlocal("scout_content_defend_name",{defender})
					else
						defenderStr=getlocal("scout_content_defend_name",{getlocal("fight_content_null")})
					end
					msgStr1=getlocal("scout_content_island",{G_getIslandName(islandType),report.level,report.place.x,report.place.y})
					if landform and landform~="" then
						terrainStr=getlocal("scout_content_terrain",{landform})
					end

					if base.wl==1 and base.goldmine==1 and report.goldMineLv and report.goldMineLv>0 then	
						local mineName=worldBaseVoApi:getMineNameByType(islandType)
						local nameStr=getlocal("bountiful")..mineName
						msgStr1=getlocal("scout_content_island",{nameStr,report.goldMineLv,report.place.x,report.place.y})
						local leftTime=tonumber(report.disappearTime-base.serverTime)
						local destr = ""
						if G_getCurChoseLanguage()=="de" then
							destr = "In"
						end
						if leftTime<=0 then
							mineStateStr=getlocal("mine_state")..":"..getlocal("goldmine")..","..getlocal("disappeared")
						else
							mineStateStr=getlocal("mine_state")..":"..getlocal("goldmine")..","..destr..GetTimeStr(leftTime)..getlocal("time_disappear")
						end
						stateColor=G_ColorYellowPro
					elseif base.richMineOpen==1 and base.landFormOpen==1 and report.richLevel and report.richLevel>0 then
						require "luascript/script/config/gameconfig/mapHeatCfg"
						mineStateStr=getlocal("mine_state")..":"..getlocal("richmine")..","..getlocal("res_output_changeto")..tostring((mapHeatCfg.resourceSpeed[report.richLevel]+1)*100).."%"
						stateColor=worldBaseVoApi:getRichMineColorByLv(report.richLevel)
					else
						mineStateStr=getlocal("mine_state")..":"..getlocal("normal")
					end
				end
				local msgStr2=getlocal("scout_content_time",{emailVoApi:getTimeStr(report.time)})
				content={{msgStr1,G_ColorWhite}}
				if mineStateStr then
					table.insert(content,{mineStateStr,stateColor})
				end
				if terrainStr then
					table.insert(content,{terrainStr,G_ColorWhite})
				-- 	content={msgStr1,terrainStr,msgStr2,defenderStr}
				-- else
				-- 	content={msgStr1,msgStr2,defenderStr}
				end
				table.insert(content,{msgStr2,G_ColorWhite})
				if base.landFormOpen==1 and base.richMineOpen==1 and richLevel and richLevel>0 then
					require "luascript/script/config/gameconfig/mapHeatCfg"
	                if mapHeatCfg.resourceSpeed[richLevel] then
						richMineStr=getlocal("scout_content_rich_mine",{richLevel,(tonumber(mapHeatCfg.resourceSpeed[richLevel])+1)*100})
						local strColor=worldBaseVoApi:getRichMineColorByLv(richLevel)
						table.insert(content,{richMineStr,strColor})
					end
				end
				table.insert(content,{defenderStr,G_ColorWhite})

				-- ÏÔÊ¾·±ÈÙ¶È
				if base.switchBoom==1 and boomStr~=nil then
					table.insert(content,{boomStr,G_ColorWhite})
				end
			end
		elseif rtype==1 then
			if islandType==7 then
				local rebelData=report.rebel or {}
				local rebelLv=rebelData.rebelLv or 0
				local rebelID=rebelData.rebelID or 0
				-- print("islandType,rebelLv,rebelID",islandType,rebelLv,rebelID)
				local target=G_getIslandName(islandType,nil,rebelLv,rebelID)
				-- print("target",target)
				local terrainStr1
				local terrainStr2		
				msgStr1=getlocal("fight_content_fight_type_2",{target})
				if aLandform and aLandform~="" then
					terrainStr1=getlocal("fight_content_terrain_1",{aLandform})
				end
				if dLandform and dLandform~="" then
					terrainStr2=getlocal("fight_content_terrain_2",{dLandform})
				end
				local richColor=G_ColorWhite
				msgStr2={getlocal("fight_content_place",{target,report.place.x,report.place.y}),richColor}
				msgStr3=getlocal("fight_content_time",{emailVoApi:getTimeStr(report.time)})
				local resultStr=getlocal("fight_content_result")..getlocal("fight_content_attack_type")
				if report.isVictory==1 then
					msgStr4={resultStr..getlocal("fight_content_result_win"),G_ownedColor}
				else
					msgStr4={resultStr..getlocal("fight_content_result_defeat"),G_notOwnedColor}
				end

				local rankPoint=0
				if report.rp and report.rp[1] and tonumber(report.rp[1]) then
					rankPoint=tonumber(report.rp[1]) or 0
				end
				if rankPoint>0 then
					msgStr6=getlocal("email_rankPoint").."+"..tostring(rankPoint)
				end
				if terrainStr1 and terrainStr2 then
					content={msgStr1,msgStr2,terrainStr1,terrainStr2,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				elseif terrainStr1 then
					content={msgStr1,msgStr2,terrainStr1,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				elseif terrainStr2 then
					content={msgStr1,msgStr2,terrainStr2,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				else
					content={msgStr1,msgStr2,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				end
			elseif islandType==8 then
				local target=G_getIslandName(islandType,nil,report.level)
				local terrainStr1
				local terrainStr2		
				msgStr1=getlocal("fight_content_fight_type_2",{target})
				if aLandform and aLandform~="" then
					terrainStr1=getlocal("fight_content_terrain_1",{aLandform})
				end
				if dLandform and dLandform~="" then
					terrainStr2=getlocal("fight_content_terrain_2",{dLandform})
				end
				local richColor=G_ColorWhite
				msgStr2={getlocal("fight_content_place",{target,report.place.x,report.place.y}),richColor}
				msgStr3=getlocal("fight_content_time",{emailVoApi:getTimeStr(report.time)})
				local resultStr=getlocal("fight_content_result")..getlocal("fight_content_attack_type")
				if report.isVictory==1 then
					msgStr4={resultStr..getlocal("fight_content_result_win"),G_ownedColor}
				else
					msgStr4={resultStr..getlocal("fight_content_result_defeat"),G_notOwnedColor}
				end

				local rankPoint=0
				if report.rp and report.rp[1] and tonumber(report.rp[1]) then
					rankPoint=tonumber(report.rp[1]) or 0
				end
				if rankPoint>0 then
					msgStr6=getlocal("email_rankPoint").."+"..tostring(rankPoint)
				end
				if terrainStr1 and terrainStr2 then
					content={msgStr1,msgStr2,terrainStr1,terrainStr2,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				elseif terrainStr1 then
					content={msgStr1,msgStr2,terrainStr1,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				elseif terrainStr2 then
					content={msgStr1,msgStr2,terrainStr2,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				else
					content={msgStr1,msgStr2,msgStr3,msgStr4,{msgStr6,{G_ColorWhite,G_ColorGreen,G_ColorWhite}}}
				end
			else
				local isAttacker=emailVoApi:isAttacker(report,chatSender)
				local target=""
				local terrainStr1
				local terrainStr2
				local mineStateStr
				local stateColor=G_ColorWhite
				if isAttacker==true then
					if aLandform and aLandform~="" then
						terrainStr1=getlocal("fight_content_terrain_1",{aLandform})
					end
					if islandType==6 then
						target=defender
						if hasHelpDefender==true then
							msgStr1=getlocal("fight_content_fight_type_2",{helpDefender})
						else
							msgStr1=getlocal("fight_content_fight_type_2",{target})
						end
						if dLandform and dLandform~="" then
							terrainStr2=getlocal("fight_content_terrain_2",{dLandform})
						end
					elseif islandType<6 then
						local nameStr=G_getIslandName(islandType)
						local curLv=report.level
						if base.wl==1 and base.goldmine==1 and report.goldMineLv and report.goldMineLv>0 then
							local mineName=worldBaseVoApi:getMineNameByType(islandType)
							nameStr=getlocal("bountiful")..mineName
							curLv=report.goldMineLv
						end
						if report.islandOwner>0 then
							target=defender
							msgStr1=getlocal("fight_content_fight_type_5",{target,nameStr})
						else
							target=nameStr
							msgStr1=getlocal("fight_content_fight_type_1",{target,curLv})
						end
						if dLandform and dLandform~="" then
							terrainStr2=getlocal("fight_content_terrain_2",{dLandform})
						end

						local destr = ""
						if G_getCurChoseLanguage()=="de" then
							destr = "In"
						end
						if base.wl==1 and base.goldmine==1 and report.goldMineLv and report.goldMineLv>0 then
							mineStateStr=getlocal("mine_state")..":"..getlocal("goldmine")..","..destr..G_getDataTimeStr(report.disappearTime,false,false)..getlocal("time_disappear")
							stateColor=G_ColorYellowPro
						elseif base.richMineOpen==1 and base.landFormOpen==1 and report.richLevel and report.richLevel>0 then
							require "luascript/script/config/gameconfig/mapHeatCfg"
							mineStateStr=getlocal("mine_state")..":"..getlocal("richmine")..","..getlocal("res_output_changeto")..tostring((mapHeatCfg.resourceSpeed[report.richLevel]+1)*100).."%"
							stateColor=worldBaseVoApi:getRichMineColorByLv(report.richLevel)
						else
							mineStateStr=getlocal("mine_state")..":"..getlocal("normal")
						end
					end
					if chatSender then
						msgStr2=getlocal("fight_content_place1",{target})
					else
						msgStr2=getlocal("fight_content_place",{target,report.place.x,report.place.y})
					end
					msgStr3=getlocal("fight_content_time",{emailVoApi:getTimeStr(report.time)})
					local resultStr=getlocal("fight_content_result")..getlocal("fight_content_attack_type")
					if report.isVictory==1 then
						msgStr4={resultStr..getlocal("fight_content_result_win"),G_ownedColor}
					else
						msgStr4={resultStr..getlocal("fight_content_result_defeat"),G_notOwnedColor}
					end
					local rankPoint=0
					if report.rp and report.rp[1] and tonumber(report.rp[1]) then
						rankPoint=tonumber(report.rp[1]) or 0
					end
					if rankPoint>0 then
						msgStr6=getlocal("email_rankPoint").."+"..tostring(rankPoint)
					end
					if terrainStr1 and terrainStr2 then
						content={msgStr1,msgStr2,{mineStateStr,stateColor},terrainStr1,terrainStr2,msgStr3,msgStr4,msgStr6}
					elseif terrainStr1 then
						content={msgStr1,msgStr2,{mineStateStr,stateColor},terrainStr1,msgStr3,msgStr4,msgStr6}
					elseif terrainStr2 then
						content={msgStr1,msgStr2,{mineStateStr,stateColor},terrainStr2,msgStr3,msgStr4,msgStr6}
					else
						content={msgStr1,msgStr2,{mineStateStr,stateColor},msgStr3,msgStr4,msgStr6}
					end
				else
					if aLandform and aLandform~="" then
						terrainStr1=getlocal("fight_content_terrain_3",{aLandform})
					end
					if islandType==6 then
						if hasHelpDefender==true then
							msgStr1=getlocal("fight_content_fight_type_9",{attacker})
						else
							msgStr1=getlocal("fight_content_fight_type_3",{attacker})
						end	
						if dLandform and dLandform~="" then
							terrainStr2=getlocal("fight_content_terrain_4",{dLandform})
						end
						if cityBoom and cityBoom~="" then
							boomStr = getlocal("boom_battle_destroy",{cityBoom})
						end
					elseif islandType<6 then
						local nameStr=G_getIslandName(islandType)
						if base.wl==1 and base.goldmine==1 and report.goldMineLv and report.goldMineLv>0 then
							local mineName=worldBaseVoApi:getMineNameByType(islandType)
							nameStr=getlocal("bountiful")..mineName
						end
						msgStr1=getlocal("fight_content_fight_type_4",{nameStr,attacker})
						if dLandform and dLandform~="" then
							terrainStr2=getlocal("fight_content_terrain_4",{dLandform})
						end
						local destr = ""
						if G_getCurChoseLanguage()=="de" then
							destr = "In"
						end
						if base.wl==1 and base.goldmine==1 and report.goldMineLv and report.goldMineLv>0 then
							mineStateStr=getlocal("mine_state")..":"..getlocal("goldmine")..","..destr..G_getDataTimeStr(report.disappearTime,false,false)..getlocal("time_disappear")
							stateColor=G_ColorYellowPro
						elseif base.richMineOpen==1 and base.landFormOpen==1 and report.richLevel and report.richLevel>0 then
							require "luascript/script/config/gameconfig/mapHeatCfg"
							mineStateStr=getlocal("mine_state")..":"..getlocal("richmine")..","..getlocal("res_output_changeto")..tostring((mapHeatCfg.resourceSpeed[report.richLevel]+1)*100).."%"
							stateColor=worldBaseVoApi:getRichMineColorByLv(report.richLevel)
						else
							mineStateStr=getlocal("mine_state")..":"..getlocal("normal")
						end
						
					end
					if chatSender then
						msgStr2=getlocal("fight_content_place1",{defender})
					else
						msgStr2=getlocal("fight_content_place",{defender,report.place.x,report.place.y})
					end
					msgStr3=getlocal("fight_content_time",{emailVoApi:getTimeStr(report.time)})
					local resultStr=getlocal("fight_content_result")..getlocal("fight_content_defende_type")
					if report.isVictory==1 then
						msgStr4={resultStr..getlocal("fight_content_result_defeat"),G_notOwnedColor}
					else
						msgStr4={resultStr..getlocal("fight_content_result_win"),G_ownedColor}
					end
					local rankPoint=0
					if report.rp and report.rp[2] and tonumber(report.rp[2]) then
						rankPoint=tonumber(report.rp[2]) or 0
					end
					if rankPoint>0 then
						msgStr6=getlocal("email_rankPoint").."+"..tostring(rankPoint)
					end
					-- ÅÐ¶Ï×ø±êÊÇ·ñÊ¹ÓÃÀ×´ïµÀ¾ß»ñµÃ
					if fromWay==1 then
						fromStr = {getlocal("war_email_promt_radar"),G_ColorYellowPro}
					end

					if terrainStr1 and terrainStr2 then
						content={msgStr1,msgStr2,{mineStateStr,stateColor},terrainStr1,terrainStr2,msgStr3,msgStr4,msgStr6}
					elseif terrainStr1 then
						content={msgStr1,msgStr2,{mineStateStr,stateColor},terrainStr1,msgStr3,msgStr4,msgStr6}
					elseif terrainStr2 then
						content={msgStr1,msgStr2,{mineStateStr,stateColor},terrainStr2,msgStr3,msgStr4,msgStr6}
					else
						content={msgStr1,msgStr2,{mineStateStr,stateColor},msgStr3,msgStr4,msgStr6}
					end
				end
			end
		elseif rtype==4 then
			local boomStr
			local mineStateStr
			local timeStr=G_getDataTimeStr(report.time,false,false)
			local nameStr=G_getIslandName(islandType)
			local color=G_ColorWhite
			local curLv=report.level
			if base.wl==1 and base.goldmine==1 and report.goldMineLv and report.goldMineLv>0 then
				mineStateStr=getlocal("mine_state")..":"..getlocal("goldmine")
				color=G_ColorYellowPro
				local mineName=worldBaseVoApi:getMineNameByType(islandType)
				nameStr=getlocal("bountiful")..mineName
				curLv=report.goldMineLv
			elseif base.richMineOpen==1 and base.landFormOpen==1 and report.richLevel and report.richLevel>0 then
				require "luascript/script/config/gameconfig/mapHeatCfg"
				mineStateStr=getlocal("mine_state")..":"..getlocal("richmine")..","..getlocal("res_output_changeto")..tostring((mapHeatCfg.resourceSpeed[report.richLevel]+1)*100).."%"
				color=worldBaseVoApi:getRichMineColorByLv(report.richLevel)
			elseif islandType==9 then
				nameStr = getlocal("allianceDomain_main")
				if report.resource then
					for resIdx,resData in pairs(report.resource) do
						if resData.key=="r6" or resData.key=="r7" then
							nameStr = resData.name
						end
					end
				end
			else
				mineStateStr=getlocal("mine_state")..":"..getlocal("normal")
			end

			msgStr1=getlocal("gather_position",{nameStr,curLv,report.place.x,report.place.y})
			table.insert(content,{msgStr1,G_ColorWhite})

			if mineStateStr then
				table.insert(content,{mineStateStr,color})
			end
			msgStr2=getlocal("returnarrivade",{timeStr})
			table.insert(content,{msgStr2,G_ColorWhite})
			msgStr3=getlocal("limitLoad",{FormatNumber(tonumber(report.fleetload))})
			table.insert(content,{msgStr3,G_ColorWhite})
			if base.switchBoom==1 then
				-- print("boom---->",boom)
				if boom then
					boomStr=getlocal("player_boom_getStr",{boom})
					table.insert(content,{boomStr,G_ColorWhite})
				end
			end
		elseif rtype==5 then

			table.insert(content,{" ",G_ColorWhite})
			msgStr1=getlocal("search_base_report_desc_1",{report.name})
			table.insert(content,{msgStr1,G_ColorWhite})
			table.insert(content,{" ",G_ColorWhite})
			msgStr2=getlocal("search_base_report_desc_2",{getlocal("alliance_info_content")})
			if report.allianceName and report.allianceName~="" then
				msgStr2=getlocal("search_base_report_desc_2",{report.allianceName})
			end
			table.insert(content,{msgStr2,G_ColorWhite})
			table.insert(content,{" ",G_ColorWhite})
			msgStr3=getlocal("world_war_power",{FormatNumber(tonumber(report.power))})
			table.insert(content,{msgStr3,G_ColorWhite})
			table.insert(content,{" ",G_ColorWhite})
			if base.isGlory==1 then
				if report.glory and report.glory[1] and report.glory[2] then
					msgStr4=getlocal("search_base_report_desc_3",{report.glory[1],report.glory[2]})
					table.insert(content,{msgStr4,G_ColorWhite})
					table.insert(content,{" ",G_ColorWhite})
				end
			end
			if report and report.place and report.place[1] then
				msgStr5=getlocal("search_base_report_desc_4",{report.place[1],report.place[2]})
				table.insert(content,{msgStr5,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
			elseif report and report.place and report.place.x then
				msgStr5=getlocal("search_base_report_desc_4",{report.place.x,report.place.y})
				table.insert(content,{msgStr5,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
			end
			local timeStr=G_getDataTimeStr(report.time,false,false)
			msgStr6=getlocal("search_base_report_desc_5",{timeStr})
			table.insert(content,{msgStr6,G_ColorWhite})
			table.insert(content,{" ",G_ColorWhite})
		elseif rtype==6 then
			local searchtype=report.searchtype
			print("searchtype",searchtype)
			if searchtype==1 then
				table.insert(content,{" ",G_ColorWhite})
				local timeStr=G_getDataTimeStr(report.time,false,false)
				msgStr1=getlocal("search_fleet_report_desc_1",{timeStr})
				table.insert(content,{msgStr1,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
				local nameStr=G_getIslandName(islandType,report.name)
				if report and report.place and report.place[1] then
					msgStr2=getlocal("search_fleet_report_desc_2",{nameStr,report.place[1],report.place[2]})
					table.insert(content,{msgStr2,G_ColorWhite})
					table.insert(content,{" ",G_ColorWhite})
				elseif report and report.place and report.place.x then
					msgStr2=getlocal("search_fleet_report_desc_2",{nameStr,report.place.x,report.place.y})
					table.insert(content,{msgStr2,G_ColorWhite})
					table.insert(content,{" ",G_ColorWhite})
				end
				msgStr3=getlocal("search_fleet_report_desc_3",{report.name})
				table.insert(content,{msgStr3,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
				msgStr4=getlocal("search_fleet_report_desc_4",{FormatNumber(tonumber(report.power))})
				table.insert(content,{msgStr4,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
				msgStr5=getlocal("search_fleet_report_desc_5",{GetTimeForItemStr(report.leftTime)})
				table.insert(content,{msgStr5,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
				msgStr6=getlocal("search_fleet_report_desc_6")
				table.insert(content,{msgStr6,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
			elseif searchtype==2 then
				-- table.insert(content,{" ",G_ColorWhite})
				msgStr1=getlocal("search_fleet_desc6")
				table.insert(content,{msgStr1,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
			elseif searchtype==3 then
				-- table.insert(content,{" ",G_ColorWhite})
				msgStr1=getlocal("search_fleet_desc4")
				table.insert(content,{msgStr1,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
				msgStr2=getlocal("search_fleet_desc5")
				table.insert(content,{msgStr2,G_ColorWhite})
				table.insert(content,{" ",G_ColorWhite})
			end
		elseif rtype==10 then
			local msgStr=getlocal("hitfly_email_content",{report.name})
			table.insert(content,{msgStr,G_ColorWhite})
		end
	end
	return content,color
end

--得到战报中我方和敌方的部队信息
function reportVoApi:getReportShipData(shipData,isAttacker)
	if shipData == nil then
		shipData = {{},{}}
	end
	local myShip={}
	local enemyShip={}
	if shipData then
		if isAttacker==true then
			if shipData[1] then
				myShip=shipData[1] or {}
			end
			if shipData[2] then
				enemyShip=shipData[2] or {}
			end
		else
			if shipData[1] then
				enemyShip=shipData[1] or {}
			end
			if shipData[2] then
				myShip=shipData[2] or {}
			end
		end
	end
	return myShip,enemyShip
end

--得到战报中我方和敌方的将领信息
function reportVoApi:getReportHeroData(heroData,isAttacker)
	if heroData == nil then
		heroData = {{{},0},{{},0}}
	end
	local myHero={}
	local enemyHero={}
	local myScore=0
	local enemyScore=0
	if heroData then
		if isAttacker==true then
			if heroData[1] then
				myHero=heroData[1][1] or {}
				myScore=heroData[1][2] or 0
			end
			if heroData[2] then
				enemyHero=heroData[2][1] or {}
				enemyScore=heroData[2][2] or 0
			end
		else
			if heroData[1] then
				enemyHero=heroData[1][1] or {}
				enemyScore=heroData[1][2] or 0
			end
			if heroData[2] then
				myHero=heroData[2][1] or {}
				myScore=heroData[2][2] or 0
			end
		end
	end
	return {myHero,enemyHero},{myScore,enemyScore}
end

--得到战报中我方和敌方的配件信息
function reportVoApi:getReportAccessoryData(accessoryData,isAttacker)
	if accessoryData == nil then
		accessoryData = {}
	end
	local myAccData={}
	local enemyAccData={}
	if isAttacker==true then
		myAccData=accessoryData[1] or {}
		enemyAccData=accessoryData[2] or {}
	else
		myAccData=accessoryData[2] or {}
		enemyAccData=accessoryData[1] or {}
	end
	local myScore=myAccData[1] or 0
	local enemyScore=enemyAccData[1] or 0
	local myAccessory=myAccData[2] or {0,0,0,0}
	local enemyAccessory=enemyAccData[2] or {0,0,0,0}

	return {myAccessory,enemyAccessory},{myScore,enemyScore}
end

--得到战报中我方和敌方的超级装备信息
function reportVoApi:getReportSuperEquipData(equipData,isAttacker)
	if equipData == nil then
		equipData = {nil,nil}
	end
	local myEquip,enemyEquip
	if isAttacker==true then
		myEquip = equipData[1] ~= 0 and equipData[1] or nil
		enemyEquip = equipData[2] ~= 0 and equipData[2] or nil
	else
		myEquip = equipData[2] ~= 0 and equipData[2] or nil
		enemyEquip = equipData[1] ~= 0 and equipData[1] or nil
	end
	return myEquip,enemyEquip
end

--得到战报中我方和敌方的海兵方阵信息
function reportVoApi:getReportArmorData(armorData,isAttacker)
	if armorData == nil then
		armorData = {}
	end
	local myData
	local enemyData
	if isAttacker==true then
		myData=armorData[1] or {}
		enemyData=armorData[2] or {}
	else
		myData=armorData[2] or {}
		enemyData=armorData[1] or {}
	end
	local myScore=myData[1] or 0
	local enemyScore=enemyData[1] or 0
	local myArmor=myData[2] or {0,0,0,0,0}
	local enemyArmor=enemyData[2] or {0,0,0,0,0}

	return {myArmor,enemyArmor},{myScore,enemyScore}
end

--得到战报中我方和敌方的将领信息
-- 1:score
-- 2:weapon
-- 3:stone  异星宝石
function reportVoApi:getReportAlienWeaponData(alienWeapon,isAttacker)
	if alienWeapon == nil then
		alienWeapon = {{0,{},{}},{0,{},{}}}
	end
	local myAlien={}
	local enemyAlien={}
	local myScore=0
	local enemyScore=0
	local myStone = {}
	local enemyStone = {}
	if alienWeapon then
		if isAttacker==true then
			if alienWeapon[1] then
				myAlien=alienWeapon[1][2] or {}
				myScore=alienWeapon[1][1] or 0
				myStone=alienWeapon[1][3] or {0,0,0}
			end
			if alienWeapon[2] then
				enemyAlien=alienWeapon[2][2] or {}
				enemyScore=alienWeapon[2][1] or 0
				enemyStone=alienWeapon[2][3] or {0,0,0}
			end
		else
			if alienWeapon[1] then
				enemyAlien=alienWeapon[1][2] or {}
				enemyScore=alienWeapon[1][1] or 0
				enemyStone=alienWeapon[1][3] or {0,0,0}
			end
			if alienWeapon[2] then
				myAlien=alienWeapon[2][2] or {}
				myScore=alienWeapon[2][1] or 0
				myStone=alienWeapon[2][3] or {0,0,0}
			end
		end
	end
	return {myAlien,enemyAlien},{myScore,enemyScore},{myStone,enemyStone}
end

--得到战报中我方和敌方的飞机信息
-- 1:score
-- 2:plane
function reportVoApi:getReportPlaneData(planeTb,isAttacker)
	if planeTb == nil then
		planeTb = {{0,0},{0,0}}
	end
	local myPlane={}
	local enemyPlane={}
	local myScore=0
	local enemyScore=0
	if planeTb then
		if isAttacker==true then
			if planeTb[1] then
				myPlane=planeTb[1][1] or nil
				myScore=planeTb[1][2] or 0
			end
			if planeTb[2] then
				enemyPlane=planeTb[2][1] or nil
				enemyScore=planeTb[2][2] or 0
			end
		else
			if planeTb[1] then
				enemyPlane=planeTb[1][1] or nil
				enemyScore=planeTb[1][2] or 0
			end
			if planeTb[2] then
				myPlane=planeTb[2][1] or nil
				myScore=planeTb[2][2] or 0
			end
		end
	end
	return {myPlane,enemyPlane},{myScore,enemyScore}
end

--得到战报中我方和敌方的战机过载信息
function reportVoApi:getReportPlaneOlData(planeOl,isAttacker)
	if planeOl == nil then
		planeOl = {{},{}}
	end
	local myData={}
	local enemyData={}
	local myScore=0
	local enemyScore=0
	if planeOl then
		if isAttacker==true then
			if planeOl[1] then
				myData=planeOl[1] or {}
				myScore=planeOl[1][1] or 0
			end
			if planeOl[2] then
				enemyData=planeOl[2] or {}
				enemyScore=planeOl[2][1] or 0
			end
		else
			if planeOl[1] then
				enemyData=planeOl[1] or {}
				enemyScore=planeOl[1][1] or 0
			end
			if planeOl[2] then
				myData=planeOl[2] or {}
				myScore=planeOl[2][1] or 0
			end
		end
	end
	return {myData,enemyData},{myScore,enemyScore}
end

--得到战报中我方和敌方的补给舰信息
function reportVoApi:getReportTenderScoreData(tenderScoreTb,isAttacker)
	if tenderScoreTb == nil then
		tenderScoreTb = {0,0}
	end
	local myScore=0
	local enemyScore=0
	if tenderScoreTb then
		if isAttacker==true then
			if tenderScoreTb[1] then
				myScore=tenderScoreTb[1] or 0
			end
			if tenderScoreTb[2] then
				enemyScore=tenderScoreTb[2] or 0
			end
		else
			if tenderScoreTb then
				enemyScore=tenderScoreTb[1] or 0
			end
			if tenderScoreTb then
				myScore=tenderScoreTb[2] or 0
			end
		end
	end
	return {myScore,enemyScore}
end


--得到战报中我方和敌方的徽章信息
function reportVoApi:getReportMedalData(medalData,isAttacker)
	if medalData == nil then
		medalData = {nil,nil}
	end
	local myMedal,enemyMedal
	if isAttacker==true then
		myMedal = (medalData[1] ~= nil and medalData[1] ~= 0) and medalData[1] or nil
		enemyMedal = (medalData[2] ~= nil and medalData[2] ~= 0) and medalData[2] or nil
	else
		myMedal = (medalData[2] ~= nil and medalData[2] ~= 0) and medalData[2] or nil
		enemyMedal = (medalData[1] ~= nil and medalData[1] ~= 0) and medalData[1] or nil
	end
	return myMedal,enemyMedal
end

--得到战报中我方和敌方的异星战略信息
function reportVoApi:getReportAlienArmsData(alienArmsData,isAttacker)
	if alienArmsData == nil then
		alienArmsData = {{0,0,0,0,0},{0,0,0,0,0}}
	end
	local myAlienArms,enemyAlienArms
	if isAttacker==true then
		myAlienArms = alienArmsData[1]~=nil and alienArmsData[1] or {0,0,0,0,0}
		enemyAlienArms = alienArmsData[2]~=nil and alienArmsData[2] or {0,0,0,0,0}
	else
		myAlienArms = alienArmsData[2]~=nil and alienArmsData[2] or {0,0,0,0,0}
		enemyAlienArms = alienArmsData[1]~=nil and alienArmsData[1] or {0,0,0,0,0}
	end
	return myAlienArms,enemyAlienArms
end

--得到战报中我方和敌方的战术组件信息
function reportVoApi:getReportTacticalData(tacticalData,isAttacker)
	if tacticalData == nil then
		return nil,nil
	end
	local myTactical,enemyTactical
	if isAttacker==true then
		myTactical = (tacticalData[1] ~= nil and tacticalData[1] ~= 0) and tacticalData[1] or nil
		enemyTactical = (tacticalData[2] ~= nil and tacticalData[2] ~= 0) and tacticalData[2] or nil
	else
		myTactical = (tacticalData[2] ~= nil and tacticalData[2] ~= 0) and tacticalData[2] or nil
		enemyTactical = (tacticalData[1] ~= nil and tacticalData[1] ~= 0) and tacticalData[1] or nil
	end
	return myTactical,enemyTactical
end

function reportVoApi:getReportZJTZData(tacticalData,isAttacker)
	if tacticalData == nil then
		return {{"0-0","0-0","0-0","0-0","0-0","0-0"},0},{{"0-0","0-0","0-0","0-0","0-0","0-0"},0}
	end
	local myTactical,enemyTactical
	if isAttacker==true then
		myTactical = (tacticalData[1] ~= nil and tacticalData[1] ~= 0) and tacticalData[1] or {{"0-0","0-0","0-0","0-0","0-0","0-0"},0}
		enemyTactical = (tacticalData[2] ~= nil and tacticalData[2] ~= 0) and tacticalData[2] or {{"0-0","0-0","0-0","0-0","0-0","0-0"},0}
	else
		myTactical = (tacticalData[2] ~= nil and tacticalData[2] ~= 0) and tacticalData[2] or {{"0-0","0-0","0-0","0-0","0-0","0-0"},0}
		enemyTactical = (tacticalData[1] ~= nil and tacticalData[1] ~= 0) and tacticalData[1] or {{"0-0","0-0","0-0","0-0","0-0","0-0"},0}
	end

	myTactical[2] = math.ceil(myTactical[2])
	enemyTactical[2] = math.ceil(enemyTactical[2])
	return myTactical,enemyTactical
end

-- 得到战报中我方和敌方的超级装备科技树技能信息
function reportVoApi:getReportSuperEquipTechTreeSkill(skillData,isAttacker)
	if skillData==nil then
		skillData = {}
	end
	local myEquipSkill,enemyEquipSkill
	if isAttacker==true then
		myEquipSkill = skillData[1]~=0 and skillData[1] or nil
		enemyEquipSkill = skillData[2]~=0 and skillData[2] or nil
	else
		myEquipSkill = skillData[2]~=0 and skillData[2] or nil
		enemyEquipSkill = skillData[1]~=0 and skillData[1] or nil
	end
	return myEquipSkill,enemyEquipSkill
end

-- 获取战舰皮肤数据
function reportVoApi:getBoatSkinData(report,isAttacker)
	local mySkin,enemySkin = {},{}
	local skinData
	if report.report and report.report.d and report.report.d.boatskin then
		skinData = report.report.d.boatskin
	end
	if skinData then
		if isAttacker==true then
			mySkin = skinData[1] 
			enemySkin = skinData[2]
		else
			mySkin = skinData[2]
			enemySkin = skinData[1]
		end
	end
	return mySkin,enemySkin
end

-- 获取战争指挥部技能数据
function reportVoApi:getWarDirectorSkillData(skillData,isAttacker)
	local mySkill,enemySkill = {},{}
	if skillData then
		if isAttacker==true then
			mySkill = skillData[1] 
			enemySkill = skillData[2]
		else
			mySkill = skillData[2]
			enemySkill = skillData[1]
		end
	end
	return mySkill,enemySkill
end

--得到战报中我方和敌方的AI信息
function reportVoApi:getReportAIData(aiReport,isAttacker)
	if aiReport == nil then
		aiReport = {{},{}}
	end
	local function getData(data)
		local qd=0
		local infoTb={}
		for k,v in pairs(data) do
			if tostring(v)~="0" then
				infoTb[k]=Split(v,"-")
				qd=qd+infoTb[k][6]
			else
				infoTb[k]=0
			end
		end
		return qd, infoTb
	end
	local qd1=0
	local qd2=0
	local myAiTb={}
	local enemyAiTb={}
	if aiReport then
		if isAttacker==true then
			if aiReport[1] then
				qd1,myAiTb=getData(aiReport[1])
			end
			if aiReport[2] then
				qd2,enemyAiTb=getData(aiReport[2])
			end
		else
			if aiReport[1] then
				qd2,enemyAiTb=getData(aiReport[1])
			end
			if aiReport[2] then
				qd1,myAiTb=getData(aiReport[2])
			end
		end
	end
	return {myAiTb, enemyAiTb}, {qd1,qd2}
end

--得到战报中我方和敌方的飞艇信息
function reportVoApi:getReportAirShipData(aiReport,isAttacker)
	-- if aiReport == nil then
	-- 	aiReport = {{},{}}
	-- end
	-- local function getData(data)
	-- 	local qd=0
	-- 	local infoTb={}
	-- 	for k,v in pairs(data) do
	-- 		if tostring(v)~="0" then
	-- 			infoTb[k]=Split(v,"-")
	-- 			qd=qd+infoTb[k][6]
	-- 		else
	-- 			infoTb[k]=0
	-- 		end
	-- 	end
	-- 	return qd, infoTb
	-- end
	
	-- return {myAiTb, enemyAiTb}, {qd1,qd2}
end
-- 获取精英战舰技能数据
function reportVoApi:getEliteShipSkillData(report,isAttacker)
	local myData,enemyData = {},{}
	local allData
	if report.report and report.report.d and report.report.d.eliteShip and report.report.d.eliteShip.skill then
		allData = report.report.d.eliteShip.skill
	end
	if allData then
		if isAttacker==true then
			myData = allData[1] 
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

-- 获取精英战舰星级数据
function reportVoApi:getEliteShipFleetStarData(report,isAttacker)
	local myData,enemyData = {},{}
	local allData
	if report.report and report.report.d and report.report.d.eliteShip and report.report.d.eliteShip.ship then
		allData = report.report.d.eliteShip.ship
	end
	if allData then
		if isAttacker==true then
			myData = allData[1] 
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

-- 获取海域科技数据
function reportVoApi:getDomainTechData(report,isAttacker,dataType)
	local allData
	if report.report and report.report.d and report.report.d.domainTech and report.report.d.domainTech then
		allData = report.report.d.domainTech
	end
	if allData then
		local myIdx,enemyIdx = 0,0
		if isAttacker==true then
			myIdx,enemyIdx = 1,2
		else
			myIdx,enemyIdx = 2,1
		end
		if dataType==1 then -- 能力对比
			local myScore,enemyScore = 0,0
			if allData[3] then
				if allData[3][myIdx] then
					for k,v in pairs(allData[3][myIdx]) do
						if v[1] and v[2] then
							myScore = myScore + domainTechVoApi:getEquipPower(v[1],v[2])
						end
					end
				end
				if allData[3][enemyIdx] then
					for k,v in pairs(allData[3][enemyIdx]) do
						if v[1] and v[2] then
							enemyScore = enemyScore + domainTechVoApi:getEquipPower(v[1],v[2])
						end
					end
				end
			end
			return myScore,enemyScore
		elseif dataType==2 then -- 发展科技强度
			local bRet1, bRet2 = 0, 0
			if allData[1] then
				if allData[1][myIdx] then
					bRet1 = allData[1][myIdx]
				end
				if allData[1][enemyIdx] then
					bRet2 = allData[1][enemyIdx]
				end
			end
			return bRet1, bRet2
		elseif dataType==3 then -- 战术科技强度
			local bRet1, bRet2 = 0, 0
			if allData[2] then
				if allData[2][myIdx] then
					bRet1 = allData[2][myIdx]
				end
				if allData[2][enemyIdx] then
					bRet2 = allData[2][enemyIdx]
				end
			end
			return bRet1, bRet2
		else
			local bRet1, bRet2 = {{},{},{},{},{},{}}, {{},{},{},{},{},{}}
			if allData[3] then
				if allData[3][myIdx] then
					bRet1 = allData[3][myIdx]
				end
				if allData[3][enemyIdx] then
					bRet2 = allData[3][enemyIdx]
				end
			end
			return bRet1, bRet2
		end
	end
	local bRet1, bRet2 = 0,0
	if dataType==4 then
		bRet1,bRet2 = {{},{},{},{},{},{}}, {{},{},{},{},{},{}}
	end
	return bRet1, bRet2
end

-- 获取配件反应堆数据
function reportVoApi:getReactorPowerData(report,isAttacker)
	local myData,enemyData = 0, 0
	local allData
	if report.report and report.report.d and report.report.d.reactorreport and report.report.d.reactorreport then
		allData = report.report.d.reactorreport
	end
	if allData then
		if isAttacker==true then
			myData = allData[1] 
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

-- 获取飞艇数据
function reportVoApi:getAirShipBattleData(report,isAttacker)
	local myData,enemyData = 0, 0
	local allData
	if report.report and report.report.d and report.report.d.asinfo then
		allData = report.report.d.asinfo
	end
	if allData then
		if isAttacker==true then
			myData = allData[1]
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

-- 获取机甲数据
function reportVoApi:getMechaInfoData(report,isAttacker)
	local myData,enemyData = 0, 0
	local allData
	if report.report and report.report.d and report.report.d.mechainfo then
		allData = report.report.d.mechainfo
	end
	if allData then
		if isAttacker==true then
			myData = allData[1]
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

-- 获取船坞改造武器数据
function reportVoApi:getDockRefitInfoData(report,isAttacker)
	local myData,enemyData = 0, 0
	local allData
	if report.report and report.report.d and report.report.d.dock then
		allData = report.report.d.dock
	end
	if allData then
		if isAttacker==true then
			myData = allData[1]
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

--舰队编制数据
function reportVoApi:getShipFormationInfoData(report,isAttacker)
	local myData,enemyData = 0, 0
	local allData
	if report.report and report.report.d and report.report.d.sftinfo then
		allData = report.report.d.sftinfo
	end
	if allData then
		if isAttacker==true then
			myData = allData[1]
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	-- myData[1] = {
	-- 	[1] = "t1007",
	-- 	[2] = "t1007",
	-- 	[3] = "t1007",
	-- 	[4] = "t1017",
	-- }
	-- enemyData[1] = {
	-- 	[1] = "t1007",
	-- 	[2] = "t1007",
	-- 	[3] = "t1007",
	-- 	[4] = "t1007",
	-- }
	return myData,enemyData
end

-- 获取间谍情报员数据
function reportVoApi:getSpyInfoData(report,isAttacker)
	local myData,enemyData = 0, 0
	local allData
	if report.report and report.report.d and report.report.d.spyreport then
		allData = report.report.d.spyreport
	end
	if allData then
		if isAttacker==true then
			myData = allData[1]
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

-- 获取战地孤岛数据
function reportVoApi:getWarLandData(report,isAttacker)
	local myData, enemyData = 0, 0
	local allData
	if report.warLandBoom then
		allData = report.warLandBoom
	end
	if allData then
		if isAttacker==true then
			myData = allData[1]
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData, enemyData
end
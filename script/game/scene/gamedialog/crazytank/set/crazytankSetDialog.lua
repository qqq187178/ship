--[[
	设置
]]

local crazytankSetDialog = class("crazytankSetDialog", smallDialog:new())

function crazytankSetDialog:dispose()
    crazytankVoApi:removeShowedDialog(self)

    eventDispatcher:removeEventListener("crazytank.set.change", self.refreshListener)
    self.refreshListener = nil

    -- if G_isApplyVersion() then
    -- 	G_rp("public/crazytank/hxtextures/crazytank_set", 1)
	-- else
    	G_rp("public/crazytank/crazytank_set", 1)	
    -- end
    
    local bgpic = "public/crazytank/crazytank_set_big_bg.jpg"
    -- if G_isApplyVersion() then
    -- 	bgpic = "public/crazytank/hxtextures/crazytank_set_big_bg.jpg"
    -- end
    CCTextureCache:sharedTextureCache():removeTextureForKey(bgpic)

	self = nil
end


function crazytankSetDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)

    -- if G_isApplyVersion() then
    -- 	G_ap("public/crazytank/hxtextures/crazytank_set", 1, true)
    -- else
    	G_ap("public/crazytank/crazytank_set", 1, true)
    -- end

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 


    self.dialogLayer=CCLayer:create()
    --背景
    local bgpic = "public/crazytank/crazytank_set_big_bg.jpg"
    -- if G_isApplyVersion() then
    -- 	bgpic = "public/crazytank/hxtextures/crazytank_set_big_bg.jpg"
    -- end
	local dialogBg = G_addSp_noPlist(self.dialogLayer, bgpic, 
							ccp( G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.5), { childNum = 1, anchorCcp = ccp(0.5, 0.5)})
    self.bgLayer=dialogBg
    self:show()

    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    --关闭
    G_createBotton(self.bgLayer, ccp(G_getW(self.bgLayer) - 40,  G_getH(self.bgLayer) - 27 ), nil, "crazytank_set_btn_close.png", "crazytank_set_btn_close.png", "crazytank_set_btn_close.png", handler(self, self.close), 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
    local titleStr = getlocal("mainOpt")
    G_addLb(self.bgLayer, ccp( 30, G_getH(self.bgLayer) - 27 ), titleStr, G_getLS(30,30),  {bold = true, fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5)})
   
    self.bgSize=CCSizeMake(G_getW(dialogBg), G_getH(dialogBg))
    G_addScale9Sp2(self.bgLayer, ccp( self.bgSize.width * 0.5,  5 ), "crazytank_set_small_bg.png", CCRect(10, 10, 1, 1),
                            CCSizeMake(self.bgSize.width - 8, self.bgSize.height - 58 ), { anchorCcp = ccp(0.5, 0)})  

	G_addSp3(self.bgLayer, ccp( self.bgSize.width * 0.5, 8), "crazytank_set_bottom_bg.png", {anchorCcp = ccp( 0.5, 0)})

    self:refreshHead()
    self:refreshSetBtnList()

    --版本号
    local versionStr
    if(G_Version == nil or tonumber(G_Version) == nil)then
        versionStr = "0" .. "."..languageManager:getLanguageVersion()
    else
        versionStr = tostring(G_Version) .. "."..languageManager:getLanguageVersion()
    end
    versionStr = getlocal("current_version", {versionStr})
    G_addLb(self.bgLayer, ccp( G_getW(self.bgLayer) - 40 , 30 ), versionStr, G_getLS(22,22),  {bold = true, fColor = ccc3(186,186,186), anchorCcp = ccp(1, 0)})


    self.refreshListener = function (event, data)
    	self:refreshHead()
    end
    eventDispatcher:addEventListener("crazytank.set.change", self.refreshListener)
end

function crazytankSetDialog:refreshHead()
	if self.topHeadBg then
		self.topHeadBg:removeFromParentAndCleanup(true)
		self.topHeadBg = nil
	end
	self.topHeadBg = G_addSp3(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5 , G_getH(self.bgLayer) - 59  ), "crazytank_set_info_bg.jpg", {anchorCcp = ccp(0.5, 1)})

	local headBg = G_addSp3(self.topHeadBg, ccp( 30 , G_getH(self.topHeadBg) * 0.5 ), "crazytank_set_head_bg.png", {anchorCcp = ccp(0, 0.5)})

	local nameBg = G_addScale9Sp2(self.topHeadBg, ccp( G_getPx(headBg) + G_getW(headBg) + 10,  G_getPy(headBg) + 2 ), "crazytank_set_name_bg.png", CCRect(6, 10, 1, 1),
                            CCSizeMake(350, 39), { anchorCcp = ccp(0, 0)})  

	local lbPx = G_getPx(nameBg) + 10
	local width = (G_getW(self.topHeadBg) - lbPx) * 0.5
	local currentServerStr = getlocal("crazytank_set_server") .. GetServerNameByID(base.curZoneID, true)
	local serverLb = G_addWrapLb2(self.topHeadBg, ccp( lbPx, G_getPy(headBg) - 25), currentServerStr,  G_getLS(22, 18), width,{ fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5) })
	local uidStr = getlocal("crazytank_set_uid") .. playerVoApi:getUid()
	G_addWrapLb2(self.topHeadBg, ccp( lbPx + width , G_getPy(serverLb)), uidStr,  G_getLS(22, 18), width,{ fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5) })
	
	G_addWrapLb2(nameBg, ccp( 20, G_getH(nameBg) * 0.5 ), playerVoApi:getPlayerName(),  G_getLS(25, 21), G_getW(nameBg) - 60 ,{ anchorCcp = ccp(0, 0.5) })
	

	--改名
	local changeNameFunc = function()
	   	if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 274 then
	   		crazyTankGuideMgr:setGuideStepField(275)
	   		crazyTankGuideMgr:toNextStep()
	   	end

   		if (G_isGermony() or G_isCrazyna()) and not G_isFreeRenamePlayerName() then
			do return end
		end

        if GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("changenameTip_Gm"), 30)
        else
            local cdTime = playerVoApi:getChangeNameCD()
            if cdTime > 0 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("changenameTip_timeLimit", {GetTimeForItemStrState(cdTime)}), 30)
            else
                require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
                mergerServersChangeNameDialog:create(self.layerNum + 1, getlocal("player_changeName"), getlocal("changenameTip_tip"), 1, nil, true, true)
            end
        end
	end

	G_addScale9Sp2(nameBg, getCenterPoint(nameBg), "crazytank_set_name_bg.png", CCRect(6, 10, 1, 1),
                            CCSizeMake(G_getW(nameBg), G_getH(nameBg)), { opacity = 0, clickWait = true,callFun = changeNameFunc, layerNum = self.layerNum, touchNum = 4, anchorCcp = ccp(0.5, 0.5)})  

	local chanceNameBtn, chanceNameMenu = G_createBotton(nameBg, ccp(G_getW(nameBg) - 3,  G_getH(nameBg) * 0.5 ), nil, "crazytank_set_btn_name_change.png", "crazytank_set_btn_name_change.png", "crazytank_set_btn_name_change.png", function() end, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(1, 0.5))

	if (G_isGermony() or G_isCrazyna()) and not G_isFreeRenamePlayerName() then
		chanceNameMenu:setVisible(false)
		chanceNameBtn:setEnabled(false)
	end

    local guideChange =  G_addSp3(chanceNameBtn, getCenterPoint(chanceNameBtn), "crazytank_saleBg.png",
    	 {opacity = 0, clickWait = true,callFun = changeNameFunc, layerNum = self.layerNum, touchNum = 4, anchorCcp = ccp(0.5, 0.5)})
    
    --头像
    local photoSp = crazytankVoApi:createPlayerHead(crazytankVoApi:getHead(), crazytankVoApi:getHfid(), crazytankVoApi:getMilitaryRank(), function()
    	--PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
    	
    	crazytankVoApi:openSetHeadChangeDialog(self.layerNum + 1)
    end)
    photoSp:setScale(G_getW(headBg) / G_getW(photoSp))
    photoSp:setAnchorPoint(ccp(0.5, 0.5))
    photoSp:setPosition( G_getW(headBg) * 0.5, G_getH(headBg) * 0.5 )
    photoSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    headBg:addChild(photoSp) 
    if crazytankVoApi:getHfid() then
    	headBg:setOpacity(0)
    end

   	local changeHeadBtn = G_addSp3(headBg, ccp( 0, 0 ), "crazytank_set_btn_head_change.png", {anchorCcp = ccp(0, 0)})

   	-- if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 273 then
   	-- 	crazyTankGuideMgr:setGuideStepField(274, guideChange)
   	-- 	crazyTankGuideMgr:toNextStep()
   	-- end
end

function crazytankSetDialog:refreshSetBtnList()
	if self.btnListNode then
		self.btnListNode:removeFromParentAndCleanup(true)
		self.btnListNode = nil
	end
	self.btnListNode = CCNode:create()
	self.bgLayer:addChild(self.btnListNode)
	self.btnListNode:setPosition(0, 0)

	local py = G_getH(self.bgLayer) - 270

	--1 音乐 2 音效
	do
		self.toggleTb = {}
		local arr = {}
			  arr[1] = {}
			  arr[1].pos = ccp(60 - G_getLS(0, 30) ,py )
			  arr[1].name = getlocal("crazytank_set_music")
			  arr[2] = {}
			  arr[2].pos = ccp(310 - G_getLS(0, 30),py )
			  arr[2].name = getlocal("crazytank_set_sound_effect")
		for index = 1, 2 do
			local info = arr[index]
			local musicSp = G_addSp3(self.btnListNode, info.pos, "crazytank_set_icon_music.png", {anchorCcp = ccp(0, 0.5)})
			local lb = G_addLb(self.btnListNode, ccp( G_getPx(musicSp) + G_getW(musicSp) + 5, G_getPy(musicSp)), info.name, G_getLS(22,22),  { fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5)})
	   
		    local select1 = CCSprite:createWithSpriteFrameName("crazytank_set_switch_left.png");
		    local select2 = CCSprite:createWithSpriteFrameName("crazytank_set_switch_left.png");
		    local menuItem1 = CCMenuItemSprite:create(select1, select2)
		    local select3 = CCSprite:createWithSpriteFrameName("crazytank_set_switch_right.png");
		    local select4 = CCSprite:createWithSpriteFrameName("crazytank_set_switch_right.png");
		    local menuItem2 = CCMenuItemSprite:create(select3, select4)

		    local settingsKey = "gameSettings_musicSetting"
		    if index == 2 then
		    	settingsKey = "gameSettings_effectSetting"
		    end

		    local function pushMenu(tag, object)
		    	local musicToggleBtn =  self.toggleTb[index]
		    	local status = musicToggleBtn:getSelectedIndex()
		    	local flag = nil
		    	if index == 1 then --音乐
		    		if status == 1 then --打开音乐
		    			-- PlayBackGroundEffect(audioCrazypetCfg.backGround)
		    			flag = 2
		    		else --关闭音乐
		    			SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
		    			flag = 1
		    		end
		    	else --音效
		    		if status == 1 then --打开音效
		    			flag = 2
		    		else --关闭音乐
		    			flag = 1
		    		end
		    	end
	    		CCUserDefault:sharedUserDefault():setIntegerForKey(settingsKey,flag)
				CCUserDefault:sharedUserDefault():flush()

		    	--PlayEffect(audioCfg.mouseClick)
		    end
		    
		    local musicToggle = CCMenuItemToggle:create(menuItem1);
		    musicToggle:addSubItem(menuItem2)
		    musicToggle:registerScriptTapHandler(pushMenu)
		    local menuAll = CCMenu:createWithItem(musicToggle)
		    menuAll:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
		    self.btnListNode:addChild(menuAll)
		    menuAll:setPosition( G_getPx(lb) + G_getW(lb) + 50, G_getPy(lb) )

		    if CCUserDefault:sharedUserDefault():getIntegerForKey(settingsKey) == 2 then
		    	musicToggle:setSelectedIndex(1)
		    else
		    	musicToggle:setSelectedIndex(0)
		    end

		    self.toggleTb[index] = musicToggle
		end
	end


	local arr = {}
		arr[1] = {} --服务器列表
		arr[1].name = getlocal("serverListOpt")
		arr[1].icon = "crazytank_set_icon_server.png"
		arr[1].callback = function()
			require "luascript/script/game/scene/gamedialog/settingsDialog/serverListDialog"
		    local td = serverListDialog:new(self, 2)
		    local tbArr = {getlocal("recentLogin"), getlocal("allServers")}
		    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("serverListOpt"), false, self.layerNum + 1, nil, nil, 2)
		    sceneGame:addChild(dialog, self.layerNum + 1)
		end

		arr[2] = {} --选择语言
		arr[2].name = getlocal("choiceLanguage")
		arr[2].icon = "crazytank_set_icon_language.png"
		arr[2].callback = function()
			require "luascript/script/game/scene/gamedialog/settingsDialog/languageDialog"
			local td = languageDialog:new()
			local params = {layerNum = self.layerNum+1, titleStr = getlocal("choiceLanguage"), width = 560, height = 850, noTouch=true}
			td:init(params)
		end

		arr[3] = {} --更换账号
		arr[3].name = getlocal("changeAccount")
		arr[3].icon = "crazytank_set_icon_change.png"
		arr[3].callback = function()

		    if crazyTankGuideMgr then
		        crazyTankGuideMgr:endNewGuid()
		    end

			self:close()
			G_changeAccount()
		end

		arr[4] = {} --联系我们
		arr[4].name = getlocal("optContactUs")
		arr[4].icon = "crazytank_set_icon_contact.png"
		arr[4].callback = function()
			G_callCustomerService(self.layerNum + 1, "graybg")
		end

		arr[5] = {} --礼品兑换
		arr[5].name = getlocal("gift_change")
		arr[5].icon = "crazytank_set_icon_gift.png"
		arr[5].callback = function()
			smallDialog:showCodeRewardDialog("graybg", CCSizeMake(550, 450), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), true, self.layerNum + 1)
		end

		arr[6] = {} --公告
		arr[6].name = getlocal("note")
		arr[6].icon = "crazytank_set_icon_notice.png"
		arr[6].note = true
		arr[6].callback = function()

			local allNote = noteVoApi:getCrazytankNote()
			local noteVo = allNote[next(allNote)] 
			if noteVo and next(noteVo) then
				local function readFunc(fn,data)
					local ret,sData=base:checkServerData(data)
					if ret==true then
						if sData.data.nmsg ~= nil then
							noteVo:setDes(sData.data.nmsg)

							noteVo.read = true
						    require "luascript/script/game/scene/gamedialog/activityAndNote/noteDetailDialog"
							local dd = noteDetailDialog:new(noteVo)
							local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("note"),false,self.layerNum+1);
							sceneGame:addChild(vd,self.layerNum+1)
							noteVoApi:updateUserDefaultAfterRead(noteVo)

							eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources", isMilitaryRankChanged = true})
						
							self:refreshSetBtnList()
						end
					end
				end
				socketHelper:noteRead(noteVo.id, readFunc)			
			else
				--飘字
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("newAllianceNoNotice"), 28)                
			end
		end

	if base.isCodeSwitch ~= 1 then
		table.remove(arr, 5)
	end

	if base.du == 1 then
        local del = {} --删除账号
		del.name = getlocal("deleteAccount")
		del.icon = "crazytank_set_icon_account_del.png"
		del.callback = function()

			if G_curPlatName() == "androidmovga" then
    			G_backToLoginScene()

				sceneGame:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.6), CCCallFunc:create(function ( ... )
					local tmpTb = {}
			        tmpTb["action"] = "customAction"
			        tmpTb["parms"] = {}
			        tmpTb["parms"]["value"] = "showDeleteAccountAgreement"
			        local cjson = G_Json.encode(tmpTb)
			        G_accessCPlusFunction(cjson)	
				end)))
	        else
	            userAccountCenterVoApi:showUserAccountDeleteDialog(self.layerNum + 1)
	        end

		end

		table.insert(arr, del)
    end

    py = py - 60
    local leftPx = self.bgSize.width * 0.25 + 10
    local rightPx = self.bgSize.width * 0.75 - 10
	for index = 1, #arr do
		local px = leftPx
		if index % 2 == 0 then px = rightPx end
		local info = arr[index]

		local onClickFunc = function()
	        if info.callback then info.callback() end
		end

		local itemSp = G_addScale9Sp2(self.btnListNode, ccp( px, py ), "crazytank_set_small_bg.png", CCRect(10, 10, 1, 1),
                            CCSizeMake(223, 58 ), { layerNum = self.layerNum, clickWait = true, callFun = onClickFunc, anchorCcp = ccp(0.5, 1)})  
		
		local iconSp = G_addSp3(itemSp, ccp(45 , G_getH(itemSp) * 0.5 ) , info.icon, {anchorCcp = ccp(0.5, 0.5)})
			
		local lbPx = 85
		G_addWrapLb2(itemSp, ccp( lbPx, G_getH(itemSp) * 0.5 ), info.name,  G_getLS(22, 18), G_getW(itemSp) - lbPx ,{ fColor = ccc3(186,186,186), anchorCcp = ccp(0, 0.5) })
	
		if index % 2 == 0 then
			py = py - G_getH(itemSp) - 30
		end

		if info.note then
	        if noteVoApi:haveCrazytank() then
	            G_addSp3(itemSp, ccp(G_getW(itemSp) - 10 , G_getH(itemSp) - 10), "crazytank_redtip.png", 
	                { tag = tag, anchorCcp = ccp(0.5, 0.5)})
	        end
		end
	end

end

return crazytankSetDialog
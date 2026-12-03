seaDrillWarEventDialog = smallDialog:new()

function seaDrillWarEventDialog:new(ships)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.ships = ships
    return nc
end

function seaDrillWarEventDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    dialogBg:setOpacity(1)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);

    G_addSp_noPlist(self.dialogLayer,"public/seaDrillWar/seaDrillWar_eventBkg.jpg",ccp(0,0),{anchorCcp=ccp(0.5,0.5)})
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local reportR = seaDrillWarVoApi:getData("reportr")
    local title = getlocal("fight_content_result_win")
    local bgSp = "seaDrillWar_winBg.png"
    local rect = CCRect(0,285,1,15)
    local titleH = self.bgSize.height-75
    local size = CCSizeMake(640,self.bgSize.height)
    if reportR == -1 then
        title = getlocal("fight_content_result_defeat")
        bgSp = "seaDrillWar_loseBg.png"
        rect = CCRect(0,250,1,15)
        titleH = self.bgSize.height-65
        size = CCSizeMake(640,self.bgSize.height-50)
    end

    G_addScale9Sp(self.bgLayer,ccp(0,0),bgSp,rect,CCSizeMake(640,self.bgSize.height),{anchorCcp=ccp(0,0)})
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,titleH),title,G_getLS(26,22),{anchorCcp=ccp(0.5,0.5)})

    self:addScore()
    -- local function nilFunc()
    -- 	self:close()
	-- end

    -- local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    -- closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    -- local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    -- closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    -- dialogBg:addChild(closeBtn)

    local eventGroup = seaDrillWarVoApi:getData("curEvents")
    print(eventGroup)
    G_dayin(seaDrillWarVoApi:getCfg("eventGroupList"))
    self.eventList = seaDrillWarVoApi:getCfg("eventGroupList")[eventGroup].events

    local XList
    if #self.eventList == 2 then
        XList = {160,480}
    elseif #self.eventList == 3 then
        XList = {110,320,530}
    end

    local shipSkinList = {
        e1="s201",
        e2="s242",
        e3="s193",
        e4={"s212","s140"},
        e5={"s211","s140"}
    }

    for k,v in pairs(self.eventList) do
        local posX = XList[k]
        local event = seaDrillWarVoApi:getCfg("eventList")[v]

        G_addSp(self.bgLayer,ccp(posX,260),"seaDrillWar_eventBg.png",{anchorCcp=ccp(0.5,0.5)})

        if v == "e1" or v == "e2" or v == "e3" then
            local skin = shipSkinList[v]
            local skinCfg = boatSkinVoApi:getSkinCfg(skin)
            local tankFrameName,showSkinFlag=boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skin,true)
            if showSkinFlag==true then
                -- self.plist = boatSkinVoApi:loadBattleSkinPlist(skinCfg.shipId)
                self.plist = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
            else
                local fleetId = tonumber(RemoveFirstChar(skinCfg.shipId))
                local fid = GetTankOrderByTankId(fleetId)
                local plist = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.plist"
                local png = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.png"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                self.plist = {plist=plist,png=png}
                -- print("~~~~~~fid: ", fid, plist, png)
            end
            -- print("~~~~~~~~tankFrameName: ", tankFrameName)
            local sprite=CCSprite:createWithSpriteFrameName(tankFrameName)
            sprite:setAnchorPoint(ccp(0.5,0.5))
            sprite:setPosition(posX,310)
            sprite:setScale(0.6)
            self.bgLayer:addChild(sprite,10) --坦克本身
            self.effectPlist = boatSkinVoApi:addSkinEffect(skinCfg.shipId,3,sprite,G_getW(sprite)/2,G_getH(sprite)/2,skin)
        else
            for k1,v1 in pairs(shipSkinList[v]) do
                local skin = v1
                local skinCfg = boatSkinVoApi:getSkinCfg(skin)
                local tankFrameName,showSkinFlag=boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skin,true,true)
                if showSkinFlag==true then
                    -- self.plist = boatSkinVoApi:loadBattleSkinPlist(skinCfg.shipId)
                    self.plist = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
                else
                    local fleetId = tonumber(RemoveFirstChar(skinCfg.shipId))
                    local fid = GetTankOrderByTankId(fleetId)
                    local plist = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.plist"
                    local png = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.png"
                    spriteController:addPlist(plist)
                    spriteController:addTexture(png)
                    self.plist = {plist=plist,png=png}
                    -- print("~~~~~~fid: ", fid, plist, png)
                end
                -- print("~~~~~~~~tankFrameName: ", tankFrameName)
                local sprite=CCSprite:createWithSpriteFrameName(tankFrameName)
                sprite:setAnchorPoint(ccp(0.5,0.5))
                sprite:setPosition(posX-20+20*k1,400-60*k1)
                sprite:setScale(0.55)
                if k1 == 2 then
                    sprite:setScale(0.43)
                end
                self.bgLayer:addChild(sprite,10) --坦克本身
                self.effectPlist = boatSkinVoApi:addSkinEffect(skinCfg.shipId,3,sprite,G_getW(sprite)/2,G_getH(sprite)/2,skin)
            end
        end

        local type = event.eventType
        G_addSp(self.bgLayer,ccp(posX+50,270),"seaDrillWar_"..type..".png",{anchorCcp=ccp(0.5,0.5),childNum=11})
        G_addWrapLb(self.bgLayer,ccp(posX,230),getlocal("seaDrillWar_eventName_"..type),G_getLS(20,16),160,{anchorCcp=ccp(0.5,0.5)})
        local descStr = getlocal("seaDrillWar_eventDesc_"..type,{event.value})
        if type == "ev3" then
            descStr = getlocal("seaDrillWar_eventDesc_"..type,{getlocal("alienArms_shipColor"..event.value)})
        end
        G_addWrapLb(self.bgLayer,ccp(posX,195),descStr,G_getLS(20,16),160,{anchorCcp=ccp(0.5,1)})
        local selectFunc = function()
            if seaDrillWarVoApi:isOpen() == false then
                G_showTipsDialog(getlocal("acOver"))
                eventDispatcher:dispatchEvent("seaDrillWar.endYX",{})
                self:close()
                do return end
            end
            if type == "ev1" then
                local shipList = seaDrillWarVoApi:getData("curShip")
                local needTip = function()
                    for k,v in pairs(shipList) do
                        if v[2] + event.value > seaDrillWarVoApi:getCfg("maxTroops") then
                            return true
                        end
                    end
                    return false
                end

                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        local tipStr = ""
                        for k,v in pairs(shipList) do
                            if v[2] + event.value > seaDrillWarVoApi:getCfg("maxTroops") then
                                tipStr = tipStr..getlocal("seaDrillWar_troopNumAtLimit",{getlocal(tankCfg[tonumber(RemoveFirstChar(v[1]))].name),seaDrillWarVoApi:getCfg("maxTroops")}).."\n"
                            else
                                tipStr = tipStr..getlocal("seaDrillWar_addNumTip",{getlocal(tankCfg[tonumber(RemoveFirstChar(v[1]))].name),event.value}).."\n"
                            end
                        end
                        seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                        -- G_showTipsDialog(tipStr)
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 350), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, G_getLS(24,20), nil, nil, nil, nil, nil, self.layerNum+1,true)
                        eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                        self:close()
                    end
                end

                if needTip() == true then
                    local sendReq = function()
                        socketHelper:seaDrillWar_chooseEvent(cb,k,nil,nil,nil)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sendReq,getlocal("dialog_title_prompt"),getlocal("seaDrillWar_troopNumLimit",{seaDrillWarVoApi:getCfg("maxTroops")}),nil,self.layerNum+1,nil,nil,function() end,getlocal("confirm"),getlocal("cancel"))
                else
                    socketHelper:seaDrillWar_chooseEvent(cb,k,nil,nil,nil)
                end
            elseif type == "ev2" then
                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                        seaDrillWarVoApi:showEv2(self.layerNum+1,self,event.value,k)
                        self:close()
                    end
                end
                socketHelper:seaDrillWar_chooseEvent(cb,k,nil,nil,nil)
            elseif type == "ev3" then
                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                        seaDrillWarVoApi:showEv3(self.layerNum+1,self,seaDrillWarVoApi:getData("eventPool"),k,seaDrillWarVoApi:getData("curShip"))
                        self:close()
                    end
                end
                socketHelper:seaDrillWar_chooseEvent(cb,k,nil,nil,nil)
            end
        end
        G_addBtn(self.bgLayer,self.layerNum,ccp(posX,80),getlocal("dailyAnswer_tab1_btn"),"seaDrillWar_greenBtn.png","seaDrillWar_greenBtn.png",selectFunc,{anchorCcp=ccp(0.5,0.5)})

    end
    G_addLb(self.bgLayer,ccp(320,30),getlocal("seaDrillWar_chooseEvent"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})

    return self.dialogLayer
end

function seaDrillWarEventDialog:addScore()
    local initH = 430
    local reportR = seaDrillWarVoApi:getData("reportr")
    if reportR == - 1 then
        initH = 440
    end

    G_addLb(self.bgLayer,ccp(320,initH),getlocal("seaDrillWar_dfWin"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    local prescore = tostring(seaDrillWarVoApi:getData("curScore") - seaDrillWarVoApi:getData("prescore"))
    local addScore = tostring(seaDrillWarVoApi:getData("prescore"))

    for i=1,#prescore,1 do
        local numSp = "seaDrillWar_rateNum"..string.sub(prescore,i,i)..".png"
        G_addSp(self.bgLayer,ccp(310+23*i,initH),numSp,{anchorCcp=ccp(0.5,0.5),scale=0.4})
    end
    G_addSp(self.bgLayer,ccp(310+23*(#prescore+1),initH),"seaDrillWar_rateAdd.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})

    local initX2 = 310+23*(#prescore+1)
    for i=1,#addScore,1 do
        local numSp = "seaDrillWar_rateNum"..string.sub(addScore,i,i)..".png"
        G_addSp(self.bgLayer,ccp(initX2+26*i,initH),numSp,{anchorCcp=ccp(0.5,0.5),scale=0.6})
    end
end
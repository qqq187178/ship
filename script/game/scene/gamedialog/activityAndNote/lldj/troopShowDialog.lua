--部队显示界面
troopShowDialog=smallDialog:new()
function troopShowDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function troopShowDialog:init(layerNum,parent,troopData)

    local troop = troopData or {}
    troop.buff=nil

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = G_SW
    self.dialogHeight = troop.buff and 855 or 705
    self.dialogHeight = self.dialogHeight + 20

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("allianceDomain_scout_troop_info"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-60))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    dialogBg:addChild(blackBg)


    local startY=self.dialogHeight-30
    --BUFF信息
    if troop.buff then 
        blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-60-150))
        blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50-150))
        local iconSize = 50
        local info = acLldjVoApi:getVo():getJdById(troop.buff)
        local effId = buffKeyMatchCodeCfg[info.id ]
        local buffCfgItem = buffEffectCfg[effId]
        local nameStr = getlocal(buffCfgItem.name)
        local valueStr = "+" .. G_getPropertyValueStr(info.id, info.value) 
        local buffStr = nameStr .. valueStr 
        local posX = self.dialogWidth * 0.5 - 25
        local buffSp = G_addSp(self.bgLayer, ccp( posX, startY), buffCfgItem.icon, {anchorCcp = ccp(1,1), layerNum = self.layerNum, callFun = function()

        end } )
        local scale = iconSize/G_getW(buffSp)
        buffSp:setScale( scale)

        
        posX = posX + 15
        local posY = startY - G_getH(buffSp, true) * 0.5
        --等级
        local lvStr = getlocal("uper_level") .. info.lv
        local lvLb = G_addLb(self.bgLayer, ccp(posX,  posY), lvStr, G_getLS(18, 16),
                    { fColor = G_ColorGreen,  anchorCcp = ccp(0, 0.5)})   
        posX = posX + G_getW(lvLb) + 10
        G_addLb(self.bgLayer, ccp(posX, posY), buffStr,  
                G_getLS(18, 16), {anchorCcp = ccp(0, 0.5)})  

    end

    local function switchTab(flag)
        self.currentShow=flag+1
    end

    local openedTb = acLldjVoApi:getCurrentSysOpened() --已开放生效的系统

    local paramsForSet = {}
    for sysKey, able in pairs(openedTb) do --生效的系统
        if not able then
            paramsForSet[sysKey] = {disable = true}--not able}
            paramsForSet[sysKey].disableTip = getlocal(string.format("lldj_%s_unlock", sysKey))
        end
    end
    -- G_addSelectTankLayer(self.troopsType,self.bgLayer,self.layerNum,changeHandler,nil,nil,nil,nil,{paramsForSet=paramsForSet})

    if troop and troop.heroList then
        heroVoApi:setHeroListForDisplay(G_troopType_LLDJ, troop.heroList)
    else
        heroVoApi:setHeroListForDisplay(G_troopType_LLDJ, nil)
    end
    local airShipId = nil
   if troop.ap and string.sub(tostring(troop.ap), 1, 1) and string.sub(tostring(troop.ap), 1, 1)=="a" then
        airShipId = troop.ap
    end
    G_addSelectTankLayer(G_troopType_LLDJ,blackBg,layerNum,switchTab,nil,nil,true,blackBg:getContentSize().height-65,{paramsForSet=paramsForSet, airShipId=airShipId})
    if troop and troop.troops then
        G_updateSelectTankLayer(G_troopType_LLDJ,blackBg,layerNum,1,troop.troops,troop.hero,nil,nil,nil,troop.aitroops)--,troop.heros,troop.equip,troop.plane,troop.equipSkill,troop.aitroops, troop.airship)
    end
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function troopShowDialog:dispose()
    -- heroVoApi:setHeroListForDisplay(G_troopType_LLDJ, nil)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil

end





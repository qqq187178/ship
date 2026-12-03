seaDrillWarOthersTeamDialog = smallDialog:new()


function seaDrillWarOthersTeamDialog:new(name,sea,seaLv,ship)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.name = name
    self.sea = sea
    self.seaLv = seaLv
    self.ship = ship
    return nc
end

function seaDrillWarOthersTeamDialog:init(layerNum, dialogSize, acDialog)
    self.plist = {}
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    local bgWidth = 540
    local bgHeight = 500
    self.dialogWidth = bgWidth

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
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
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("seaDrillWar_othersTeam",{self.name}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addSp(self.bgLayer,ccp(0,self.bgSize.height-50),"seaDrillWar_seaFlag.png",{anchorCcp=ccp(0,1)})
    G_addScale9Sp(self.bgLayer,ccp(558,self.bgSize.height-50),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(396,234),{anchorCcp=ccp(1,1)})
    G_addSp(self.bgLayer,ccp(558,self.bgSize.height-50),"seaDrillWar_powerBg.png",{anchorCcp=ccp(1,1)})

    print(self.sea)
    print(self.seaLv)
    local seaCfg = seaDrillWarVoApi:getCfg("areaList")["ar"..self.sea][self.seaLv]
    G_addSp(self.bgLayer,ccp(80,250),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(80,250),"seaDrillWar_seaArea"..self.sea..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(80,190),"LV"..self.seaLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    local attrCb = function()
        seaDrillWarVoApi:showAttrDetail(self.layerNum+1,ccp(320,G_SH/2))
    end
    for k,v in pairs(seaCfg.baseAttr) do
        G_addLb(self.bgLayer,ccp(70,190-45 * k),getlocal("purifying_common")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.bgLayer,ccp(90,190-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.bgLayer,ccp(110,190-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
    end

    G_addLb(self.bgLayer,ccp(70,155-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(self.bgLayer,ccp(90,155-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
    G_addLb(self.bgLayer,ccp(110,155-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.bgLayer,ccp(70,120-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(18,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(self.bgLayer,ccp(90,120-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
    G_addLb(self.bgLayer,ccp(110,120-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
    
    local posTb = {
        ccp(240,220),
        ccp(360,220),
        ccp(480,220),
        ccp(240,130),
        ccp(360,130),
        ccp(480,130),
    }
    local power = seaDrillWarVoApi:getPower(self.ship)
    for k,v in pairs(self.ship) do
        local shipInfo = function()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
            seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(v[1])), self.layerNum + 1,nil,nil,nil,seaCfg)
        end
        local tank = tankCfg[tonumber(RemoveFirstChar(v[1]))]
        G_addSp(self.bgLayer,posTb[k],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.6,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
        -- G_addSp(self.bgLayer,posTb[k],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.25})
        local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(v[1])),shipInfo)
        icon:setPosition(posTb[k])
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
        icon:setScale(0.55)
        self.bgLayer:addChild(icon,2)
        self.plist[k] = plist
        G_addLb(self.bgLayer,ccp(posTb[k].x+40,posTb[k].y-35),v[2],18,{anchorCcp=ccp(1,0),childNum=3})
    end
    -- G_addLb(self.bgLayer,ccp(340,230),getlocal("world_war_power",{FormatNumber(power)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(340,290),"seaDrillWar_wjPower.png",{anchorCcp=ccp(0.5,0.5)})        
    local powerStr = tostring(power)
    for i=1,#powerStr,1 do
        local numSp = "seaDrillWar_wjNum"..string.sub(powerStr,i,i)..".png"
        G_addSp(self.bgLayer,ccp(345+22*i,290),numSp,{anchorCcp=ccp(0.5,0.5)})
    end
    return self.dialogLayer
end

function seaDrillWarOthersTeamDialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarOthersTeamDialog:dispose()
    self:removePic()
end
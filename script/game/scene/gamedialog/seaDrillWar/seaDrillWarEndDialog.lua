seaDrillWarEndDialog = smallDialog:new()

function seaDrillWarEndDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function seaDrillWarEndDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.plist = {}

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
            eventDispatcher:dispatchEvent("seaDrillWar.endYX",{})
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
    
    G_addScale9Sp(self.bgLayer,ccp(0,0),"seaDrillWar_endBkg.png",CCRect(0,150,1,15),CCSizeMake(640,512),{anchorCcp=ccp(0,0)})
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-90),getlocal("seaDrillWar_end"),G_getLS(26,22),{anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer,ccp(10,self.bgSize.height-130),"seaDrillWar_endSeaFlag.png",{anchorCcp=ccp(0,1)})
    G_addSp(self.bgLayer,ccp(630,self.bgSize.height-130),"seaDrillWar_powerBg.png",{anchorCcp=ccp(1,1)})

    self.sea = tonumber(seaDrillWarVoApi:getData("curSea"))
    self.seaLv = seaDrillWarVoApi:getData("curSeaLv")[self.sea]
    self.ship = seaDrillWarVoApi:getData("curShip")
    local seaCfg = seaDrillWarVoApi:getCfg("areaList")["ar"..self.sea][self.seaLv]
    G_addSp(self.bgLayer,ccp(120,330),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(120,330),"seaDrillWar_seaArea"..self.sea..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(120,280),"LV"..self.seaLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local attrCb = function()
        seaDrillWarVoApi:showAttrDetail(self.layerNum+1,ccp(320,G_SH/2))
    end

    for k,v in pairs(seaCfg.baseAttr) do
        G_addLb(self.bgLayer,ccp(100,285-45 * k),getlocal("purifying_common")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.bgLayer,ccp(125,285-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.bgLayer,ccp(150,285-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    end

    G_addLb(self.bgLayer,ccp(100,245-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(self.bgLayer,ccp(125,245-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
    G_addLb(self.bgLayer,ccp(150,245-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.bgLayer,ccp(100,205-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(self.bgLayer,ccp(125,205-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
    G_addLb(self.bgLayer,ccp(150,205-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local posTb = {
        ccp(310,280),
        ccp(430,280),
        ccp(550,280),
        ccp(310,200),
        ccp(430,200),
        ccp(550,200),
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
        -- G_addSp(self.bgLayer,posTb[k],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.35})
        local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(v[1])),shipInfo)
        icon:setPosition(posTb[k])
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
        icon:setScale(0.7)
        self.bgLayer:addChild(icon,2)
        self.plist[k] = plist
        G_addLb(self.bgLayer,ccp(posTb[k].x+40,posTb[k].y-30),v[2],18,{anchorCcp=ccp(1,0),childNum=3})
    end
    -- G_addLb(self.bgLayer,ccp(340,310),getlocal("world_war_power",{FormatNumber(power)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(340,360),"seaDrillWar_wjPower.png",{anchorCcp=ccp(0.5,0.5)})        
    local powerStr = tostring(power)
    for i=1,#powerStr,1 do
        local numSp = "seaDrillWar_wjNum"..string.sub(powerStr,i,i)..".png"
        G_addSp(self.bgLayer,ccp(365+22*i,360),numSp,{anchorCcp=ccp(0.5,0.5)})
    end
    G_addLb(self.bgLayer,ccp(320,100),getlocal("seaDrillWar_endDesc",{seaDrillWarVoApi:getData("curWin")}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local closeFunc = function()
        eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
        self:close()
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(320,50),getlocal("confirm"),"seaDrillWar_greenBtn.png","seaDrillWar_greenBtn.png",closeFunc,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function seaDrillWarEndDialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarEndDialog:dispose()
    self:removePic()
end
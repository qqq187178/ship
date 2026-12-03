seaDrillWarEv2Dialog = smallDialog:new()

function seaDrillWarEv2Dialog:new(value,eidx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.value = value
    self.eidx = eidx
    return nc
end

function seaDrillWarEv2Dialog:init(layerNum, dialogSize, acDialog)
    self.plist = {}
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("seaDrillWar_eventName_ev2"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addLb(self.bgLayer,ccp(270,370),getlocal("seaDrillWar_selectPos",{self.value}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    

    self.shipList = seaDrillWarVoApi:getData("curShip")
    self.selected = 0

    self.shipNode = CCNode:create()
    self.shipNode:setPosition(0,0)
    self.bgLayer:addChild(self.shipNode)
    
    self:initShip()
    self.arriveLimit = false

    local qdFunc = function()
        if seaDrillWarVoApi:isOpen() == false then
            G_showTipsDialog(getlocal("acOver"))
            eventDispatcher:dispatchEvent("seaDrillWar.endYX",{})
            self:close()
            do return end
        end
        local sendReq = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                    eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                    if self.arriveLimit then
                        G_showTipsDialog(getlocal("seaDrillWar_troopNumAtLimit",{getlocal(tankCfg[tonumber(RemoveFirstChar(self.shipList[self.selected][1]))].name),seaDrillWarVoApi:getCfg("maxTroops")}))
                    else
                        G_showTipsDialog(getlocal("seaDrillWar_addNumTip",{getlocal(tankCfg[tonumber(RemoveFirstChar(self.shipList[self.selected][1]))].name),self.value}))
                    end
                    self.acDialog:close()
                    self:close()
                end
            end
            socketHelper:seaDrillWar_chooseEvent(cb,nil,self.selected,nil,nil)
        end
        if self.shipList[self.selected][2] + self.value > seaDrillWarVoApi:getCfg("maxTroops") then
            local continueAdd = function()
                self.arriveLimit = true
                sendReq()
            end
            -- G_showSureAndCancle(self.layerNum+1,getlocal("seaDrillWar_troopNumLimit",{seaDrillWarVoApi:getCfg("maxTroops")}),sendReq,nil)
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),continueAdd,getlocal("dialog_title_prompt"),getlocal("seaDrillWar_troopNumLimit",{seaDrillWarVoApi:getCfg("maxTroops")}),nil,self.layerNum+1,nil,nil,function() end,getlocal("confirm"),getlocal("cancel"))
        else
            sendReq()
        end
    end
    self.qdBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(270,60),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",qdFunc,{anchorCcp=ccp(0.5,0.5)})

    if self.selected == 0 then
        self.qdBtn:setEnabled(false)
    end
    
    return self.dialogLayer
end

function seaDrillWarEv2Dialog:initShip()
    self.shipNode:removeAllChildrenWithCleanup(true)
    self:removePic()

    G_addScale9Sp(self.shipNode,ccp(270,220),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(535,220),{anchorCcp=ccp(0.5,0.5)})
    local posTb = {
        ccp(90,270),
        ccp(270,270),
        ccp(450,270),
        ccp(90,170),
        ccp(270,170),
        ccp(450,170),
    }
    for i=1,6,1 do
        local ship = self.shipList[i]
        if ship == nil then
            G_addSp(self.shipNode,posTb[i],"troops_boatBkg.png",{anchorCcp=ccp(0.5,0.5)})
            G_addSp(self.shipNode,posTb[i],"troops_num"..i..".png",{anchorCcp=ccp(0.5,0.5)})
        else
            -- local item = {o={}}
            -- item.o[""..ship[1]] = seaDrillWarVoApi:getCfg("iNitTroops")
            -- G_addItem(self.shipNode,self.layerNum,posTb[i],80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

            local shipInfo = function()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
                seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(ship[1])), self.layerNum + 1,nil,nil,nil,seaDrillWarVoApi:getSeaCfg())
            end
            local check = function()
                self.selected = i
                self:initShip()
                self.qdBtn:setEnabled(true)
            end

            local tank = tankCfg[tonumber(RemoveFirstChar(ship[1]))]
            G_addSp(self.shipNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.7})
            -- G_addSp(self.shipNode,posTb[i],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.25,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
            local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(ship[1])),shipInfo)
            icon:setPosition(posTb[i])
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
            icon:setScale(0.7)
            self.shipNode:addChild(icon,2)
            self.plist[i] = plist
            G_addLb(self.shipNode,ccp(posTb[i].x+50,posTb[i].y-40),ship[2],18,{anchorCcp=ccp(1,0),childNum=3})

            G_addBtn(self.shipNode,self.layerNum,ccp(posTb[i].x,posTb[i].y-40),"","newUI_check_1.png","newUI_check_1.png",check,{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=11})
            if self.selected == i then
                G_addSp(self.shipNode,ccp(posTb[i].x,posTb[i].y-40),"newUI_check_2.png",{anchorCcp=ccp(0.5,0.5)})
            end
        end
    end
end

function seaDrillWarEv2Dialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarEv2Dialog:dispose()
    self:removePic()
end
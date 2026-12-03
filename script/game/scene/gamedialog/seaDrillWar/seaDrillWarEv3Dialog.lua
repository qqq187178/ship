seaDrillWarEv3Dialog = smallDialog:new()

function seaDrillWarEv3Dialog:new(ships,eidx,shipList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.ships=ships
    self.eidx=eidx
    self.shipList=shipList
    return nc
end

function seaDrillWarEv3Dialog:init(layerNum, dialogSize, acDialog)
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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("seaDrillWar_eventName_ev3",{}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addLb(self.bgLayer,ccp(270,730),getlocal("seaDrillWar_addNewShip"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    
    -- self.shipList = seaDrillWarVoApi:getData("curShip")
    self.selected1 = 0
    self.selected2 = 0

    self.selectNode = CCNode:create()
    self.selectNode:setPosition(0,0)
    self.bgLayer:addChild(self.selectNode)
    self:initSelect()

    G_addLb(self.bgLayer,ccp(270,340),getlocal("seaDrillWar_removeShip"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.curNode = CCNode:create()
    self.curNode:setPosition(0,0)
    self.bgLayer:addChild(self.curNode)
    self:initShip()

    local qdFunc = function()
        if seaDrillWarVoApi:isOpen() == false then
            G_showTipsDialog(getlocal("acOver"))
            eventDispatcher:dispatchEvent("seaDrillWar.endYX",{})
            self:close()
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                G_showTipsDialog(getlocal("armyuniform_tips"))
                eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                self.acDialog:close()
                self:close()
            end
        end
        local troops,troopsnum = {},{}
        for k,v in pairs(self.shipList) do
            troops[k] = v[1]
            troopsnum[k] = v[2]
        end
        socketHelper:seaDrillWar_chooseEvent(cb,nil,self.selected2,self.selected1,true,troops,troopsnum)
    end
    self.qdBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(360,50),getlocal("confirm"),"newUI_btn4.png","newUI_btn4.png",qdFunc,{anchorCcp=ccp(0.5,0.5)})

    if self.selected1 == 0 or self.selected2 == 0 then
        self.qdBtn:setEnabled(false)
    else
        self.qdBtn:setEnabled(true)
    end

    local jumpFunc = function()
        if seaDrillWarVoApi:isOpen() == false then
            G_showTipsDialog(getlocal("acOver"))
            eventDispatcher:dispatchEvent("seaDrillWar.endYX",{})
            self:close()
            do return end
        end
        local jumpCb = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                    eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                    self.acDialog:close()
                    self:close()
                end
            end
            socketHelper:seaDrillWar_chooseEvent(cb,nil,nil,nil,false)
        end
        -- G_showSureAndCancle(self.layerNum,getlocal("seaDrillWar_noChangeTip"),jumpCb,nil)
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpCb,getlocal("dialog_title_prompt"),getlocal("seaDrillWar_noChangeTip"),nil,self.layerNum+1,nil,nil,function() end,getlocal("confirm"),getlocal("cancel"))
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(180,50),getlocal("seaDrillWar_noChange"),"newUI_btn5.png","newUI_btn5.png",jumpFunc,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function seaDrillWarEv3Dialog:initSelect()
    self.selectNode:removeAllChildrenWithCleanup(true)
    for k,v in pairs(self.ships) do
        local posX = 180*k-90
        local tank = tankCfg[tonumber(RemoveFirstChar(v))]

        local selectFunc = function()
            self.selected1 = k
            self:initSelect()    
            if self.selected1 == 0 or self.selected2 == 0 then
                self.qdBtn:setEnabled(false)
            else
                self.qdBtn:setEnabled(true)
            end
        end

        G_addSp(self.selectNode,ccp(posX,540),"seaDrillWar_selectBg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.85,callFun=selectFunc,layerNum=self.layerNum})
        if self.selected1 == k then
            G_addSp(self.selectNode,ccp(posX,540),"seaDrillWar_selectdBg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.85})
        end
        G_addSp(self.selectNode,ccp(posX,565),tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.4})
        local function showInfoHandler(hd, fn, idx)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
            seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(v)), self.layerNum + 1,nil,nil,nil,seaDrillWarVoApi:getSeaCfg())
        end
        local tipItem = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", showInfoHandler)
        tipItem:setAnchorPoint(ccp(0,1))
        tipItem:setPosition(posX+40,700)
        local tipMenu = CCMenu:createWithItem(tipItem)
        tipMenu:setPosition(0,0)
        tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.selectNode:addChild(tipMenu, 5)

        G_addLb(self.selectNode,ccp(posX,480),getlocal(tank.name),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorWhite})

        G_addSp(self.selectNode,ccp(posX-65,440),"newAttIcon_dmg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addSp(self.selectNode,ccp(posX-65,400),"newAttIcon_maxhp.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})

        G_addLb(self.selectNode,ccp(posX-45,456),tank.attack,16,{anchorCcp=ccp(0,0.5)})
        G_addLb(self.selectNode,ccp(posX-45,416),tank.life,16,{anchorCcp=ccp(0,0.5)})
        G_addPro(self.selectNode,ccp(posX-45,440),"seaDrillWar_barAtk.png","seaDrillWar_barBg.png",tank.attack,2600,{anchorCcp=ccp(0,0.5),scaleX=0.8})
        G_addPro(self.selectNode,ccp(posX-45,400),"seaDrillWar_barHp.png","seaDrillWar_barBg.png",tank.life,9150,{anchorCcp=ccp(0,0.5),scaleX=0.8})
    end
end

function seaDrillWarEv3Dialog:initShip()
    self.curNode:removeAllChildrenWithCleanup(true)
    self:removePic()
    G_addScale9Sp(self.curNode,ccp(270,200),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(525,220),{anchorCcp=ccp(0.5,0.5)})
    local posTb = {
        ccp(110,250),
        ccp(270,250),
        ccp(430,250),
        ccp(110,150),
        ccp(270,150),
        ccp(430,150),
    }
    for i=1,6,1 do
        local ship = self.shipList[i]
        if ship == nil then
            G_addSp(self.curNode,posTb[i],"troops_boatBkg.png",{anchorCcp=ccp(0.5,0.5)})
            G_addSp(self.curNode,posTb[i],"troops_num"..i..".png",{anchorCcp=ccp(0.5,0.5)})
        else
            -- local item = {o={}}
            -- item.o[""..ship[1]] = seaDrillWarVoApi:getCfg("iNitTroops")
            -- G_addItem(self.curNode,self.layerNum,posTb[i],80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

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
            local tank = tankCfg[tonumber(RemoveFirstChar(ship[1]))]
            G_addSp(self.curNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
            -- G_addSp(self.curNode,posTb[i],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.3,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
            local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(ship[1])),shipInfo)
            icon:setPosition(posTb[i])
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
            icon:setScale(0.7)
            self.curNode:addChild(icon,2)
            self.plist[i] = plist
            G_addLb(self.curNode,ccp(posTb[i].x+50,posTb[i].y-40),ship[2],18,{anchorCcp=ccp(1,0),childNum=3})

            local check = function()
                self.selected2 = i
                self:initShip()
                if self.selected1 == 0 or self.selected2 == 0 then
                    self.qdBtn:setEnabled(false)
                else
                    self.qdBtn:setEnabled(true)
                end
            end
            G_addBtn(self.curNode,self.layerNum,ccp(posTb[i].x,posTb[i].y-40),"","newUI_check_1.png","newUI_check_1.png",check,{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=11})
            if self.selected2 == i then
                G_addSp(self.curNode,ccp(posTb[i].x,posTb[i].y-40),"newUI_check_2.png",{anchorCcp=ccp(0.5,0.5)})
            end
        end
    end
end

function seaDrillWarEv3Dialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarEv3Dialog:dispose()
    self:removePic()
end
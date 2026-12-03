seaDrillWarSelectShipDialog = commonDialog:new()

function seaDrillWarSelectShipDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function seaDrillWarSelectShipDialog:initTableView()
    self:initTitle()
end

function seaDrillWarSelectShipDialog:initTitle()
    self.panelLineBg:setVisible(false)
    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_selectBkg.png",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})
    self.canSelectShip = seaDrillWarVoApi:getData("curShipList")

    self.plist = {}

    self.selectNode = CCNode:create()
    self.selectNode:setPosition(0,0)
    self.bgLayer:addChild(self.selectNode)

    self.curNode = CCNode:create()
    self.curNode:setPosition(0,0)
    self.bgLayer:addChild(self.curNode)

    self.curShip = seaDrillWarVoApi:getData("curShip")
    self.curLength = #self.curShip
    self.selected = 0
    self:initSelect()
    self:initCur()

    G_addLb(self.bgLayer,ccp(320,G_SH-510),getlocal("seaDrillWar_selectShipDesc"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})
    G_addSp(self.bgLayer,ccp(320,G_SH-560),"seaDrillWar_teamTitle.png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(320,G_SH-560),getlocal("seaDrillWar_myTeam"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local qdFunc = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                self.canSelectShip = seaDrillWarVoApi:getData("curShipList")
                self.curShip = seaDrillWarVoApi:getData("curShip")
                self.curLength = #self.curShip
                self.selected = 0
                self.qdBtn:setEnabled(false)
                self:initSelect()
                self:initCur()
                if self.curLength == 6 then
                    self:close()
                    seaDrillWarVoApi:showSelectSea(self.layerNum)
                end
            end
        end
        socketHelper:seaDrillWar_chooseTroop(cb,self.selected)
    end
    self.qdBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(320,60),getlocal("confirm"),"newUI_btn8.png","newUI_btn8.png",qdFunc,{anchorCcp=ccp(0.5,0.5)})
    self.qdBtn:setEnabled(self.selected ~= 0)
end

function seaDrillWarSelectShipDialog:initSelect()
    self.selectNode:removeAllChildrenWithCleanup(true)
    self.canSelectShip = seaDrillWarVoApi:getData("curShipList")
    G_dayin(self.canSelectShip)
    for k,v in pairs(self.canSelectShip) do
        local posX = 210*k-95
        local tank = tankCfg[tonumber(RemoveFirstChar(v))]

        local selectFunc = function()
            self.selected = k
            self.curShip[self.curLength+1] = {v,seaDrillWarVoApi:getCfg("iNitTroops")}
            self:initSelect()
            self:initCur()
            self.qdBtn:setEnabled(true)
        end
        local bkg = "seaDrillWar_selectBg"..math.ceil(tank.troopLevel)..".png"
        if self.selected == k then
            bkg = "seaDrillWar_selectdBg"..math.ceil(tank.troopLevel)..".png"
        end

        G_addSp(self.selectNode,ccp(posX,G_SH-280),bkg,{anchorCcp=ccp(0.5,0.5),callFun=selectFunc,layerNum=self.layerNum})
        G_addSp(self.selectNode,ccp(posX,G_SH-250),tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.5})

        local function showInfoHandler(hd, fn, idx)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
            seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(v)), self.layerNum + 1)
        end
        local tipItem = GetButtonItem("BtnInfor.png", "BtnInfor_Down.png", "BtnInfor_Down.png", showInfoHandler)
        tipItem:setAnchorPoint(ccp(0,1))
        tipItem:setPosition(posX+50,G_SH-100)
        local tipMenu = CCMenu:createWithItem(tipItem)
        tipMenu:setPosition(0,0)
        tipMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.selectNode:addChild(tipMenu, 5)

        G_addLb(self.selectNode,ccp(posX,G_SH-350),getlocal(tank.name),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorWhite})

        G_addSp(self.selectNode,ccp(posX-70,G_SH-410),"newAttIcon_dmg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addSp(self.selectNode,ccp(posX-70,G_SH-450),"newAttIcon_maxhp.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})

        G_addLb(self.selectNode,ccp(posX-45,G_SH-394),tank.attack,16,{anchorCcp=ccp(0,0.5)})
        G_addLb(self.selectNode,ccp(posX-45,G_SH-434),tank.life,16,{anchorCcp=ccp(0,0.5)})
        G_addPro(self.selectNode,ccp(posX-45,G_SH-410),"seaDrillWar_barAtk.png","seaDrillWar_barBg.png",tank.attack,2600,{anchorCcp=ccp(0,0.5)})
        G_addPro(self.selectNode,ccp(posX-45,G_SH-450),"seaDrillWar_barHp.png","seaDrillWar_barBg.png",tank.life,9150,{anchorCcp=ccp(0,0.5)})
    end
end

function seaDrillWarSelectShipDialog:initCur()
    self.curNode:removeAllChildrenWithCleanup(true)
    local posTb = {
        ccp(110,G_SH-660),
        ccp(320,G_SH-660),
        ccp(530,G_SH-660),
        ccp(110,G_SH-780),
        ccp(320,G_SH-780),
        ccp(530,G_SH-780),
    }
    for i=1,6,1 do
        local ship = self.curShip[i]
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
                seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(ship[1])), self.layerNum + 1)
            end
            local tank = tankCfg[tonumber(RemoveFirstChar(ship[1]))]
            G_addSp(self.curNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5)})
            local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(ship[1])),shipInfo)
            icon:setPosition(posTb[i])
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
            icon:setScale(0.9)
            self.curNode:addChild(icon,2)
            self.plist[i] = plist
            -- G_addSp(self.curNode,posTb[i],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.4,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
            G_addLb(self.curNode,ccp(posTb[i].x+50,posTb[i].y-50),ship[2],18,{anchorCcp=ccp(1,0),childNum=3})
        end
    end
end

function seaDrillWarSelectShipDialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarSelectShipDialog:dispose()
    self:removePic()
end
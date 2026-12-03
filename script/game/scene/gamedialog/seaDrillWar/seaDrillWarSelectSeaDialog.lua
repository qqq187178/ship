seaDrillWarSelectSeaDialog = commonDialog:new()

function seaDrillWarSelectSeaDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    return nc
end

function seaDrillWarSelectSeaDialog:initTableView()
    self:initTitle()
end

function seaDrillWarSelectSeaDialog:initTitle()
    self.panelLineBg:setVisible(false)
    self.plist = {}
    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_selectBkg.png",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})
    self.selected = 1
    local tvCallFunc = function(cell,size,idx,cellH)
        local selectFunc = function()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.selected = idx+1
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                self:initSeaInfo()
            end
        end
        G_addSp(cell,ccp(60,50),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5)})
        if self.selected == idx+1 then
            G_addSp(cell,ccp(60,50),"seaDrillWar_areaSelected.png",{anchorCcp=ccp(0.5,0.5)})
            G_addSp(cell,ccp(60,20),"seaDrillWar_areaArrow.png",{anchorCcp=ccp(0.5,0.5)})
        end
        G_addBtn(cell,self.layerNum,ccp(60,50),"","seaDrillWar_seaArea"..(idx+1)..".png","seaDrillWar_seaArea"..(idx+1)..".png",selectFunc,{anchorCcp=ccp(0.5,0.5)})
    end
    self.tv = G_createTableView(CCSizeMake(640,100),7,CCSizeMake(135,100),tvCallFunc,true)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(0,G_SH-170)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    
    self.bgLayer:addChild(self.tv)

    local leftFunc = function()
        self.selected = self.selected - 1
        if self.selected == 0 then
            self.selected = 7
        end
        self.tv:reloadData()
        if self.selected <= 4 then
            self.tv:recoverToRecordPoint(CCPointMake(0,0))
        else
            self.tv:recoverToRecordPoint(CCPointMake(math.max(-305,-135*(self.selected-4)),0))
        end
        self:initSeaInfo()
    end
    local rightFunc = function()
        self.selected = self.selected + 1
        if self.selected == 8 then
            self.selected = 1
        end
        self.tv:reloadData()
        if self.selected <= 4 then
            self.tv:recoverToRecordPoint(CCPointMake(0,0))
        else
            self.tv:recoverToRecordPoint(CCPointMake(math.max(-305,-135*(self.selected-4)),0))
        end
        self:initSeaInfo()
    end

    local leftBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(0,G_SH-150),"","seaDrillWar_seaArrow.png","seaDrillWar_seaArrow.png",leftFunc,{anchorCcp=ccp(0,0),touchNum=5})

    local rightBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(640,G_SH-150),"","seaDrillWar_seaArrow.png","seaDrillWar_seaArrow.png",rightFunc,{anchorCcp=ccp(0,0),touchNum=5})
    rightBtn:setScaleX(-1)

    self.infoNode = CCNode:create()
    self.infoNode:setPosition(0,0)
    self.bgLayer:addChild(self.infoNode)

    self:initSeaInfo()

    G_addLb(self.bgLayer,ccp(320,G_SH-510),getlocal("seaDrillWar_selectSeaDesc"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})
    G_addSp(self.bgLayer,ccp(320,G_SH-560),"seaDrillWar_teamTitle.png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(320,G_SH-560),getlocal("seaDrillWar_myTeam"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.shipList = seaDrillWarVoApi:getData("curShip")
    self:initMyTeam()

    local qdFunc = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                eventDispatcher:dispatchEvent("seaDrillWar.startYX")
                self:close()
            end
        end
        local troops,troopsnum = {},{}
        for k,v in pairs(self.shipList) do
            troops[k] = v[1]
            troopsnum[k] = v[2]
        end
        socketHelper:seaDrillWar_chooseArea(cb,"ar"..self.selected,troops,troopsnum)
    end

    G_addLb(self.bgLayer,ccp(320,130),getlocal("seaDrillWar_areaCantChange"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})
    G_addBtn(self.bgLayer,self.layerNum,ccp(320,60),getlocal("confirm"),"newUI_btn8.png","newUI_btn8.png",qdFunc,{anchorCcp=ccp(0.5,0.5)})
end

function seaDrillWarSelectSeaDialog:initSeaInfo()
    self.infoNode:removeAllChildrenWithCleanup(true)
    G_addSp(self.infoNode,ccp(320,G_SH-180),"seaDrillWar_areaBkg.png",{anchorCcp=ccp(0.5,1)})
    local attrCb = function()
        seaDrillWarVoApi:showAttrDetail(self.layerNum+1,ccp(320,G_SH/2))
    end
    local curLv = seaDrillWarVoApi:getData("curSeaLv")[self.selected]
    local seaCfg = seaDrillWarVoApi:getCfg("areaList")["ar"..self.selected][curLv]

    G_addSp(self.infoNode,ccp(100,G_SH-240),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.infoNode,ccp(100,G_SH-240),"seaDrillWar_seaArea"..self.selected..".png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.infoNode,ccp(100,G_SH-300),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addLb(self.infoNode,ccp(100,G_SH-350),getlocal("seaDrillWar_kezhi"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(self.infoNode,ccp(140,G_SH-350),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    G_addSp(self.infoNode,ccp(140,G_SH-350),"seaDrillWar_seaArea"..string.sub(seaCfg.restrainAid,3) ..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})

    G_addLb(self.infoNode,ccp(100,G_SH-400),getlocal("seaDrillWar_beikezhi"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(self.infoNode,ccp(140,G_SH-400),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    G_addSp(self.infoNode,ccp(140,G_SH-400),"seaDrillWar_seaArea"..string.sub(seaCfg.beRestrainedAid,3) ..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})


    if curLv < #seaDrillWarVoApi:getCfg("areaList")["ar"..self.selected] then
        G_addSp(self.infoNode,ccp(290,G_SH-300),"seaDrillWar_curLv.png",{anchorCcp=ccp(0.5,0.5),scaleX=1.13})
        G_addSp(self.infoNode,ccp(510,G_SH-300),"seaDrillWar_nextLv.png",{anchorCcp=ccp(0.5,0.5),scaleX=1.13})
        G_addLb(self.infoNode,ccp(290,G_SH-210),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        for k,v in pairs(seaCfg.baseAttr) do
            G_addLb(self.infoNode,ccp(270,G_SH-220-45 * k),getlocal("purifying_common")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
            G_addSp(self.infoNode,ccp(295,G_SH-220-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
            G_addLb(self.infoNode,ccp(320,G_SH-220-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        end

        G_addLb(self.infoNode,ccp(270,G_SH-260-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(295,G_SH-260-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(320,G_SH-260-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        G_addLb(self.infoNode,ccp(270,G_SH-300-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(295,G_SH-300-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(320,G_SH-300-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        
        local seaCfg2 = seaDrillWarVoApi:getCfg("areaList")["ar"..self.selected][curLv+1]
        G_addLb(self.infoNode,ccp(510,G_SH-210),"LV"..curLv+1,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        for k,v in pairs(seaCfg2.baseAttr) do
            G_addLb(self.infoNode,ccp(490,G_SH-220-45 * k),getlocal("purifying_common")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
            G_addSp(self.infoNode,ccp(515,G_SH-220-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
            G_addLb(self.infoNode,ccp(540,G_SH-220-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        end
        
        G_addLb(self.infoNode,ccp(490,G_SH-260-45 * #seaCfg2.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(515,G_SH-260-45 * #seaCfg2.baseAttr),"newAttIcon_"..seaCfg2.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(540,G_SH-260-45 * #seaCfg2.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg2.attr1),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        G_addLb(self.infoNode,ccp(490,G_SH-300-45 * #seaCfg2.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(515,G_SH-300-45 * #seaCfg2.baseAttr),"newAttIcon_"..seaCfg2.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(540,G_SH-300-45 * #seaCfg2.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg2.attr2),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

        self.p2Num = seaDrillWarVoApi:getData("p2")
        local sjFunc = function()
            if self.p2Num < FormatItem(seaCfg2.upProp)[1].num then
                local giftList = seaDrillWarVoApi:getCfg("giftList")
                local zgTimes = seaDrillWarVoApi:getData("zgTimes")
                local lqTimes = seaDrillWarVoApi:getData("lqTimes")
                if lqTimes[SizeOfTable(giftList)] < giftList["gf"..SizeOfTable(giftList)].limit then
                    seaDrillWarVoApi:showZg(self.layerNum+1,self,1)
                else
                    G_showTipsDialog(getlocal("backstage30055"))
                end
                do return end
            end
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                    self:initSeaInfo()
                    G_showTipsDialog(getlocal("aiTroops_lb18"))
                end
            end
            socketHelper:seaDrillWar_levelUp(cb,"ar"..self.selected)
        end

        G_addSp(self.infoNode,ccp(400,G_SH-300),"seaDrillWar_areaLvUp.png",{anchorCcp=ccp(0.5,0.5)})

        G_addItem(self.infoNode,self.layerNum,ccp(380,G_SH-400),40,FormatItem(seaDrillWarVoApi:getCfg("upProp"))[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true,touchNum=11})
        self.p2NumLb = G_addLb(self.infoNode,ccp(420,G_SH-400),self.p2Num.."/"..FormatItem(seaCfg2.upProp)[1].num,20,{anchorCcp=ccp(0.5,0.5)})

        local sjBtn = G_addBtn(self.infoNode,self.layerNum,ccp(400,G_SH-440),getlocal("upgradeBuild"),"newUI_btn4.png","newUI_btn4.png",sjFunc,{anchorCcp=ccp(0.5,0.5)})
        -- if self.p2Num < FormatItem(seaCfg2.upProp)[1].num then
        --     sjBtn:setEnabled(false)
        -- end

        local mjFunc = function()
            seaDrillWarVoApi:showLvMax(self.layerNum+1,ccp(320,G_SH/2),self.selected)
        end
        G_addBtn(self.infoNode,self.layerNum,ccp(600,G_SH-210),"","seaDrillWar_mjyl.png","seaDrillWar_mjyl.png",mjFunc,{anchorCcp=ccp(0.5,0.5),touchNum=11})
    else
        G_addSp(self.infoNode,ccp(400,G_SH-300),"seaDrillWar_nextLv.png",{anchorCcp=ccp(0.5,0.5),scaleX=1.13})
        G_addLb(self.infoNode,ccp(400,G_SH-210),"LV"..curLv,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        for k,v in pairs(seaCfg.baseAttr) do
            G_addLb(self.infoNode,ccp(380,G_SH-220-45 * k),getlocal("purifying_common")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
            G_addSp(self.infoNode,ccp(405,G_SH-220-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
            G_addLb(self.infoNode,ccp(430,G_SH-220-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        end

        G_addLb(self.infoNode,ccp(380,G_SH-260-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(405,G_SH-260-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(430,G_SH-260-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        G_addLb(self.infoNode,ccp(380,G_SH-300-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(self.infoNode,ccp(405,G_SH-300-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5,callFun=attrCb,layerNum=self.layerNum,touchNum=11})
        G_addLb(self.infoNode,ccp(430,G_SH-300-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

        G_addLb(self.infoNode,ccp(400,G_SH-440),getlocal("alliance_lvmax"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    local giftList = seaDrillWarVoApi:getCfg("giftList")
    local zgTimes = seaDrillWarVoApi:getData("zgTimes")
    local lqTimes = seaDrillWarVoApi:getData("lqTimes")

    local zgFunc = function()
        if lqTimes[SizeOfTable(giftList)] >= giftList["gf"..SizeOfTable(giftList)].limit then
            G_showTipsDialog(getlocal("backstage14006"))
            do return end
        end
        seaDrillWarVoApi:showZg(self.layerNum+1,self,1)
    end
    local zgBtn = G_addBtn(self.infoNode,self.layerNum,ccp(580,G_SH-430),"","seaDrillWar_reward.png","seaDrillWar_reward.png",zgFunc,{anchorCcp=ccp(0.5,0.5)})

    for k,v in pairs(zgTimes) do
        if zgTimes[k] > lqTimes[k] then
            E_addEff1(zgBtn)
        end
    end
end

function seaDrillWarSelectSeaDialog:initMyTeam()
    self.teamLayer = CCLayer:create()
    self.teamLayer:setPosition(0,0)
    self.bgLayer:addChild(self.teamLayer)

    self.teamNode = CCNode:create()
    self.teamNode:setPosition(0,0)
    self.teamLayer:addChild(self.teamNode)

    local x12 = 215
    local x23 = 425
    local y01 = G_SH-600
    local y12 = G_SH-720
    local y23 = G_SH-840

    local getIdx = function(x,y)
        if y>y01 or y<y23 then
            return 0
        end
        if x < x12 and y >= y12 then
            return 1
        end
        if x >= x12 and x < x23 and y >= y12 then
            return 2
        end
        if x >= x23 and y >= y12 then
            return 3
        end
        if x < x12 and y< y12 then
            return 4
        end
        if x >= x12 and x < x23 and y < y12 then
            return 5
        end
        if x >= x23 and y < y12 then
            return 6
        end
    end

    self.initPos = 0
    self.enPos = 0

    self.shipSp={}
    self.shipNum={}
    local resetShip = function()
        self.teamNode:removeAllChildrenWithCleanup(true)

        local posTb = {
            ccp(110,G_SH-660),
            ccp(320,G_SH-660),
            ccp(530,G_SH-660),
            ccp(110,G_SH-780),
            ccp(320,G_SH-780),
            ccp(530,G_SH-780),
        }
        self:removePic()
        for i=1,6,1 do
            local ship = self.shipList[i]
            if ship == nil then
                G_addSp(self.teamNode,posTb[i],"troops_boatBkg.png",{anchorCcp=ccp(0.5,0.5)})
                G_addSp(self.teamNode,posTb[i],"troops_num"..i..".png",{anchorCcp=ccp(0.5,0.5)})
            else
                -- local item = {o={}}
                -- item.o[""..ship[1]] = ship[2]
                -- G_addItem(self.teamNode,self.layerNum,posTb[i],80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

                local tank = tankCfg[tonumber(RemoveFirstChar(ship[1]))]
                G_addSp(self.teamNode,posTb[i],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5)})
                -- self.shipSp[i] = G_addSp(self.teamNode,posTb[i],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.4})
                local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(ship[1])))
                icon:setPosition(posTb[i])
                -- icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
                icon:setScale(0.9)
                self.teamNode:addChild(icon,2)
                self.shipSp[i] = icon
                self.plist[i] = plist
                self.shipNum[i] = G_addLb(self.teamNode,ccp(posTb[i].x+50,posTb[i].y-50),ship[2],18,{anchorCcp=ccp(1,0),childNum=3})
            end
        end
    end

    self.teamLayer:registerScriptTouchHandler(function (fn,x,y,touch)

        if fn=="began" then
            self.initPos = getIdx(x,y)
            print(self.initPos)
            return 1
        elseif fn == "moved" then
            if y<y01 and y>y23 and self.initPos ~= 0 then
                self.shipSp[self.initPos]:setPosition(x,y)
                self.shipNum[self.initPos]:setPosition(x+40,y-40)
            end
            -- local targetX = self.furnNode:getPositionX()+(x-self.initX)
            -- if y < 570 or y > 880 or targetX < -280 or targetX > 0 then
            --     do return end
            -- end
            -- self.furnNode:setPositionX(targetX)
        elseif fn=="ended" then
            self.endPos = getIdx(x,y)
            if self.initPos ~= 0 and self.endPos ~= 0 and self.initPos ~= self.endPos then
                local t = self.shipList[self.initPos]
                self.shipList[self.initPos] = self.shipList[self.endPos]
                self.shipList[self.endPos] = t
                resetShip()
            end
            if self.initPos ~= 0 and self.endPos == 0 then
                resetShip()
            end
            if self.initPos ~= 0 and self.initPos == self.endPos then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
                seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(self.shipList[self.initPos][1])), self.layerNum + 1)
                resetShip()
            end
        end
    end,false,-(self.layerNum-1)*20-3,false)

    self.teamLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.teamLayer:setTouchEnabled(true)
    resetShip()
end

function seaDrillWarSelectSeaDialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
end

function seaDrillWarSelectSeaDialog:dispose()
    self:removePic()
end
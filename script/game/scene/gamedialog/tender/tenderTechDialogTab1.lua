-- 补给舰科技页签一  add by wangdongqi [2022/02/10]

tenderTechDialogTab1={}

function tenderTechDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.techIndex = 1
    nc.allShipSp = {} 
    nc.allLvSp = {}
	return nc
end

function tenderTechDialogTab1:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	return self.bgLayer
end

function tenderTechDialogTab1:initTableView()
	local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.tendertech then
            tenderTechVoApi:formatData(sData.data.tendertech)
            self:addMainDialog()
        end
    end
    socketHelper:tenderTech_refresh(realSwitchSubTab)
end

function tenderTechDialogTab1:addMainDialog()
    local bkg = G_addSp_noPlist(self.bgLayer, "public/tender/tenderTech_bg_tab1.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    G_addInfoBtn(bkg, self.layerNum, ccp(G_getW(bkg) - 25, G_getH(bkg) - 95), 4, "tenderTech_tab1_info", {childNum=10, anchorCcp=ccp(1, 0.5), paramTb={}})
    -- 技能描述等 
    local redbg = G_addSp(bkg, ccp(0, G_getH(bkg) - 120), "tenderTech_tab1_topname_bg.png", {anchorCcp=ccp(0,0.5)})
    local lvspstr = {"tenderTech_star_1.png","tenderTech_star_2.png","tenderTech_star_3.png","tenderTech_star_4.png", "tenderTech_star_5.png"}
    local function techShowCallBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        require "luascript/script/game/scene/gamedialog/tender/tenderTechShowSmallDialog"
		local sDialog = tenderTechShowSmallDialog:new()
		sDialog:init(self.layerNum + 1)
    end
    for i = 1, 5 do
        self.allLvSp[i] =  G_addSp(redbg, ccp(50, G_getH(redbg)/2), lvspstr[i], {childNum = 2,layerNum = 1, touchNum = 9000, anchorCcp=ccp(0.5,0.5), callFun = techShowCallBack})
        self.allLvSp[i]:setVisible(false)
    
        if i == tenderTechVoApi:getAllTechLv() then
            self.allLvSp[i]:setVisible(true)
        end
    end
    if tenderTechVoApi:getAllTechLv() == 0 then
        self.allLvSp[1]:setVisible(true)
    end
    self.bufflb =  G_addWrapLb(redbg, ccp(110, G_getH(redbg)/2),getlocal("tenderTech_buff_"..tenderTechVoApi:getAllTechLv()), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})

    local spstr = {"tenderTech_ship_1.png","tenderTech_ship_2.png","tenderTech_ship_3.png","tenderTech_ship_4.png"}
    for i = 1, 4 do
        self.allShipSp[i] =  G_addSp(bkg, ccp(G_getW(bkg)/ 2 + 30, G_getH(bkg) - 300), spstr[i], {anchorCcp=ccp(0.5,0.5)})
        if i == 2 then
            self.allShipSp[i]:setPosition(G_getW(bkg)/ 2 - 30, G_getH(bkg) - 300)
        end
        self.allShipSp[i]:setVisible(false)
        if i == self.techIndex then
            self.allShipSp[i]:setVisible(true)
        end

        local rotateBy1 = CCRotateTo:create(1,-1)
        local rotateBy2 = CCRotateTo:create(1,0)
		local acArr=CCArray:create()
		acArr:addObject(rotateBy1)
	    acArr:addObject(rotateBy2)
	    local seq=CCSequence:create(acArr)
		self.allShipSp[i]:runAction(CCRepeatForever:create(seq))
        local effidx = 1 
        if i == 2 then
            effidx = 3
        elseif i == 1 then
            effidx = 4
        elseif i == 4 then
            effidx = 2
        end
        local effstr = "tenderTech_shipWater_"..effidx.."_"
        local eff = G_addOneEff(self.allShipSp[i], ccp(G_getW(self.allShipSp[i])/2, G_getH(self.allShipSp[i])/2), 10, effstr, {delay = 0.1, scale = 4, childNum=1,  isblend=false})
        if i == 2 then
            eff:setPosition(G_getW(self.allShipSp[i])/2 - 30, G_getH(self.allShipSp[i])/2 - 50)
        elseif i == 1 then
            eff:setPosition(G_getW(self.allShipSp[i])/2 - 20, G_getH(self.allShipSp[i])/2 - 40)
        elseif i == 4 then
            eff:setPosition(G_getW(self.allShipSp[i])/2, G_getH(self.allShipSp[i])/2)
        end
    end
    self.bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("tenderTech_botom_bg.png", CCRect(109,182, 2, 1), function()end)
    self.bottomBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 55))
    self.bottomBg:setContentSize(CCSize(640, 105))
    self.bottomBg:setOpacity(0)
    self.bottomBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.bottomBg , 3)
    self:addBottom()

    -- 添加文本描述底框
    self.centerBg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, 0), "tenderTech_info_bg.png", {anchorCcp=ccp(0.5,0),childNum = 2})
    self.centerBg:setOpacity(0)
    self:addCenter()
end

function tenderTechDialogTab1:addBottom()
    local downNode = LuaCCScale9Sprite:createWithSpriteFrameName("tenderTech_botom_bg.png", CCRect(109, 52, 2, 1),function()end)
    downNode:setPosition(ccp(self.bottomBg:getContentSize().width / 2, self.bottomBg:getContentSize().height / 2))
    downNode:setContentSize(CCSize(640, 105))
    self.bottomBg:addChild(downNode)
    local bottwidth = self.bottomBg:getContentSize().width
    local bottheight = self.bottomBg:getContentSize().height   

    local maxlv = SizeOfTable(tenderTechVoApi.techCfg.techList[self.techIndex]) -- 最大科技等级
    local nowlv = tenderTechVoApi.tech[self.techIndex]
    local isAllEnough = true
    if nowlv < maxlv then
        local costProp = FormatItem(tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].upProps, nil, true)
        local itemW1 = 60
        local midW1 = 10
        local sx = 60
        for k,v in pairs(costProp) do
            local icon,iconScale
            icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(40+ 220*(k- 1), 90))
            downNode:addChild(icon)
            local nownum = 0
            if v.type == "tenderTech" then
                nownum =  tenderTechVoApi[v.key]
            elseif v.type == "ten" and v.eType == "exp" then
                nownum = tenderVoApi:getExp()
            else
                nownum = tenderVoApi:getMaterialNum(v.key)
            end
            local numLb=GetTTFLabel(FormatNumber(nownum).."/"..FormatNumber(v.num),22)
            numLb:setPosition(ccp(70+ 220*(k- 1), 90))
            numLb:setAnchorPoint(ccp(0,0.5))
            downNode:addChild(numLb)
            if nownum < v.num then
                isAllEnough = false
                numLb:setColor(ccc3(249, 78, 65))
            end
        end
        local function upgrateCallBack()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if isAllEnough == false then 
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tenderTech_prop_notenough"),30)
                do return end
            end
            if nowlv >= maxlv then
                do return end
            end
            if self.levelUpFlag == true then
                do return end
            end
            self.levelUpFlag = true
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.tendertech then
                    tenderTechVoApi:formatData(sData.data.tendertech)
                    G_addOneEff(self.centerBg, ccp(self.centerBg:getContentSize().width/2, self.centerBg:getContentSize().height - 75), 10, "tenderTech_upTips_", {isOne = true, delay = 0.1, scale = 1, childNum=10, isblend=false})

                    local function updataRefreshCallback()
                        for i = 1, 4 do
                            self.allShipSp[i]:setVisible(false)
                            if i == self.techIndex then
                                self.allShipSp[i]:setVisible(true)
                            end
                        end
                        for i = 1, 5 do
                            self.allLvSp[i]:setVisible(false)
                            if i == tenderTechVoApi:getAllTechLv() then
                                self.allLvSp[i]:setVisible(true)
                            end
                        end
                        if tenderTechVoApi:getAllTechLv() == 0 then
                            self.allLvSp[1]:setVisible(true)
                        end
                        if self.bufflb and tolua.cast(self.bufflb,"CCLabelTTF") then
                            self.bufflb:setString(getlocal("tenderTech_buff_"..tenderTechVoApi:getAllTechLv()))
                        end 
                        self.centerBg:removeAllChildrenWithCleanup(true)
                        self:addCenter()
                        self.bottomBg:removeAllChildrenWithCleanup(true)
                        self:addBottom()
                        self.levelUpFlag = nil
                    end
                    local delayn= CCDelayTime:create(1)
                    local callFuncn1=CCCallFuncN:create(updataRefreshCallback)
                    local acArr1=CCArray:create()
                    acArr1:addObject(delayn)
                    acArr1:addObject(callFuncn1)
                    local seq1=CCSequence:create(acArr1)
                    self.centerBg:runAction(seq1)
                else
                    self.levelUpFlag = nil
                end
            end
            socketHelper:tenderTech_uptech(realSwitchSubTab,  self.techIndex)
        end
        local uplvbtbn = G_addBtn(self.bottomBg, self.layerNum, ccp(bottwidth/2, 55), getlocal("tendertech_upgrate"), "tenderTech_upgrade_btn.png", "tenderTech_upgrade_btn.png", upgrateCallBack, {anchorCcp=ccp(0.5,1), tag=0, childNum=2, touchNum = 15})
    else
        G_addWrapLb(self.bottomBg, ccp(bottwidth/2, 70), getlocal("tendertech_maxLv"), G_getLS(26,20), 0, {fColor =ccc3(249, 78, 65),anchorCcp=ccp(0.5,0.5), childNum=1}) 
    end  
end

function tenderTechDialogTab1:addCenter()
    local centernode = G_addSp(self.centerBg, ccp(self.centerBg:getContentSize().width / 2, self.centerBg:getContentSize().height / 2), "tenderTech_info_bg.png", {anchorCcp=ccp(0.5,0.5)})
    --- 添加科技等级
    G_addSp(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  120), "tenderTech_info_cell.png", {anchorCcp=ccp(0.5,0.5)})
    G_addSp(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  190), "tenderTech_info_cell.png", {anchorCcp=ccp(0.5,0.5)})
    G_addSp(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  260), "tenderTech_info_cell.png", {anchorCcp=ccp(0.5,0.5)})
    local maxlv = SizeOfTable(tenderTechVoApi.techCfg.techList[self.techIndex]) -- 最大科技等级
    local nowlv = tenderTechVoApi.tech[self.techIndex]
    if nowlv < maxlv and nowlv ~= 0  then
        local nextarrow = G_addSp(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  75), "tenderTech_arrow_ye.png", {anchorCcp=ccp(0.5,0.5)})
        nextarrow:setFlipX(true)
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 40, G_getH(centernode) -  75), "LV."..nowlv, G_getLS(26,20), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2 + 40, G_getH(centernode) -  75), "LV."..(nowlv+1), G_getLS(26,20), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        --下面8条描述
        local lb1  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  120), getlocal("tendertech_dmg", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.dmg *100}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  120), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.dmg - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.dmg)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
       
        local lb2  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  120), getlocal("tendertech_maxhp", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.maxhp*100}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb2:getPositionX()+ lb2:getContentSize().width + 10, G_getH(centernode) -  120), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.maxhp - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.maxhp)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
        
        local lb3  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  155), getlocal("tendertech_accuracy", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.accuracy*100}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  155), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.accuracy - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.accuracy)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb4  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  155), getlocal("tendertech_evade", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.evade*100}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb4:getPositionX()+ lb4:getContentSize().width + 10, G_getH(centernode) -  155), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.evade - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.evade)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
     
        local lb5  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  190), getlocal("tendertech_crit", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.crit*100}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  190), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.crit - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.crit)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb6  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  190), getlocal("tendertech_anticrit", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.anticrit*100}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb6:getPositionX()+ lb6:getContentSize().width + 10, G_getH(centernode) -  190), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.anticrit - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.anticrit)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
    
        local lb7  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  225), getlocal("tendertech_arp", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.arp}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  225), "+"..(tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.arp - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.arp), G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb8  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  225), getlocal("tendertech_armor", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.armor}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb8:getPositionX()+ lb8:getContentSize().width + 10, G_getH(centernode) -  225), "+"..(tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.armor - tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.armor), G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb9  = G_addLb(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  260), getlocal("tendertech_AI", {tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.aiDmg_reduce*100}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addLb(centernode, ccp(lb9:getPositionX()+ lb9:getContentSize().width/2 + 10, lb9:getPositionY()), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.aiDmg_reduce-tenderTechVoApi.techCfg.techList[self.techIndex][nowlv].attr.aiDmg_reduce)*100).."%", G_getLS(20,16), {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
    elseif  nowlv == 0 then
        local nextarrow = G_addSp(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  75), "tenderTech_arrow_ye.png", {anchorCcp=ccp(0.5,0.5)})
        nextarrow:setFlipX(true)
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 40, G_getH(centernode) -  75), "LV."..nowlv, G_getLS(26,20), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2 + 40, G_getH(centernode) -  75), "LV."..(nowlv+1), G_getLS(26,20), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        --下面8条描述
        local lb1  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  120), getlocal("tendertech_dmg", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  120), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.dmg)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
       
        local lb2  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  120), getlocal("tendertech_maxhp", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb2:getPositionX()+ lb2:getContentSize().width + 10, G_getH(centernode) -  120), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.maxhp)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
        
        local lb3  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  155), getlocal("tendertech_accuracy", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  155), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.accuracy)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb4  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  155), getlocal("tendertech_evade", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb4:getPositionX()+ lb4:getContentSize().width + 10, G_getH(centernode) -  155), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.evade)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
     
        local lb5  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  190), getlocal("tendertech_crit", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  190), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.crit)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb6  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  190), getlocal("tendertech_anticrit", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb6:getPositionX()+ lb6:getContentSize().width + 10, G_getH(centernode) -  190), "+"..((tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.anticrit)*100).."%", G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
    
        local lb7  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  225), getlocal("tendertech_arp", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 90, G_getH(centernode) -  225), "+"..(tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.arp), G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb8  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  225), getlocal("tendertech_armor", {0}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        G_addWrapLb(centernode, ccp(lb8:getPositionX()+ lb8:getContentSize().width + 10, G_getH(centernode) -  225), "+"..(tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.armor), G_getLS(20,16), 0, {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})

        local lb9  = G_addLb(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  260), getlocal("tendertech_AI", {0}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addLb(centernode, ccp(lb9:getPositionX()+ lb9:getContentSize().width/2 + 10, lb9:getPositionY()), "+"..(tenderTechVoApi.techCfg.techList[self.techIndex][nowlv+1].attr.aiDmg_reduce*100).."%", G_getLS(20,16), {fColor = ccc3(107, 237, 113), anchorCcp=ccp(0,0.5), childNum=1})
    else
        G_addWrapLb(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  75), "LV."..(maxlv), G_getLS(26,20), 0, {anchorCcp=ccp(0.5,0.5), childNum=1})
        --下面8条描述
        local lb1  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  120), getlocal("tendertech_dmg", {(tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.dmg*100)}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})   
        local lb2  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  120), getlocal("tendertech_maxhp", {(tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.maxhp*100)}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        local lb3  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  155), getlocal("tendertech_accuracy", {(tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.accuracy*100)}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        local lb4  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  155), getlocal("tendertech_evade", {(tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.evade*100)}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        local lb5  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  190), getlocal("tendertech_crit", {(tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.crit*100)}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        local lb6  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  190), getlocal("tendertech_anticrit", {(tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.anticrit*100)}), G_getLS(20,16), 0, {anchorCcp=ccp(0,0.5), childNum=1})
        local lb7  = G_addWrapLb(centernode, ccp(G_getW(centernode)/2  - 100, G_getH(centernode) -  225), getlocal("tendertech_arp", {tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.arp}), G_getLS(20,16), 0, {anchorCcp=ccp(1,0.5), childNum=1})
        local lb8  = G_addLb(centernode, ccp(G_getW(centernode)/2  + 60, G_getH(centernode) -  225), getlocal("tendertech_armor", {tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.armor}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})
        local lb9  = G_addLb(centernode, ccp(G_getW(centernode)/2, G_getH(centernode) -  260), getlocal("tendertech_AI", {tenderTechVoApi.techCfg.techList[self.techIndex][maxlv].attr.aiDmg_reduce*100}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})
    end
    local toplb = G_addWrapLb(centernode, ccp(centernode:getContentSize().width/2 , centernode:getContentSize().height - 25), getlocal("tenderTech_ship_name_"..self.techIndex), G_getLS(22,18), 350, {anchorCcp=ccp(0.5,0.5), childNum=1})
    toplb:setHorizontalAlignment(kCCTextAlignmentCenter)
    --添加四个按钮
    for i =1, 4 do
        local function selectTechCallBack(tag)
            if self.techIndex == tag then
                return
            end
            self.techIndex = tag
            for i = 1, 4 do
                self.allShipSp[i]:setVisible(false)
                if i == self.techIndex then
                    self.allShipSp[i]:setVisible(true)
                end
            end
            for i = 1, 5 do
                self.allLvSp[i]:setVisible(false)
                if i == tenderTechVoApi:getAllTechLv() then
                    self.allLvSp[i]:setVisible(true)
                end
            end
            if tenderTechVoApi:getAllTechLv() == 0 then
                self.allLvSp[1]:setVisible(true)
            end
            self.centerBg:removeAllChildrenWithCleanup(true)
            self:addCenter()
            self.bottomBg:removeAllChildrenWithCleanup(true)
            self:addBottom()

        end
        local btnstr = "tenderTech_shipbtn_an.png"
        if self.techIndex == i then
            btnstr = "tenderTech_shipbtn_li.png"
        end
        local techbtn = G_addBtn(self.centerBg, self.layerNum, ccp(73 + ((i-1) * 157), self.centerBg:getContentSize().height  + 75), "", btnstr, btnstr, selectTechCallBack, {anchorCcp=ccp(0.5,1), tag=i, childNum=2, touchNum = 15})
        local spStr = "tenderTech_ship_"..i..".png"
        local sp = G_addSp(techbtn, ccp(G_getW(techbtn)/2, G_getH(techbtn)/2 + 20), spStr, {scale = 0.2, anchorCcp=ccp(0.5,0.5)})
        if i ~= self.techIndex then
            sp:setColor(G_ColorGray)
        end
        if i == 2 then
            sp:setPosition(G_getW(techbtn)/2, G_getH(techbtn)/2 + 30)
        end
    end
end

function tenderTechDialogTab1:tick()
	
end

function tenderTechDialogTab1:dispose()
	for k,v in pairs(self.allShipSp) do
        self.allShipSp[k]=nil
    end
    self.allShipSp=nil

    for k,v in pairs(self.allLvSp) do
        self.allLvSp[k]=nil
    end
    self.allLvSp=nil
    self.bottomBg = nil 
    self.centerBg = nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self = nil
end
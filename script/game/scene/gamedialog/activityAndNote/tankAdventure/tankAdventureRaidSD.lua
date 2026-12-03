tankAdventureRaidSD=newSmallDialog:new()

function tankAdventureRaidSD:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventureRaidSD:initContent()
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self.needRefresh = nil
        self:close()
    end

    local bg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 0), "tankAdventure_sdBg.png", CCRect(240, 25, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp = ccp(0.5,0), childNum=0})
    local mw,mh = G_getW(bg), G_getH(bg)

    -- 标题
    local titleBg = G_addScale9Sp(bg, ccp(mw/2+2,G_getH(bg) + 4), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(self.dialogWidth, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),self.titleStr,G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1), touchNum=5, childNum=1})

    -- 背景板
    local mid_black = G_addScale9Sp(bg, ccp(mw / 2, 135), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(528, 158), { anchorCcp = ccp(0.5, 0), childNum=0})

    self:refresh() 
end

function tankAdventureRaidSD:refresh() 
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    local cfg = tankAdventureVoApi:getCfg()

    local curLevel = 1
    local levelName,levelCfg
    if self.dataTb.raidType == 1 then
        curLevel = tankAdventureVoApi:getMaxLevel()
        levelCfg = cfg.fuben0[curLevel]
        local arr = Split(levelCfg.level, ",")
        levelName = string.format("%s %s-%s", getlocal("tankAdventure_levelLb"..arr[1]), arr[2], arr[3])
    else
        curLevel = tankAdventureVoApi:getFubenMaxLv(self.dataTb.raidType-1)
        if self.dataTb.raidType == 2 then
            levelCfg = cfg.fuben1[curLevel]
        elseif self.dataTb.raidType == 3 then
            levelCfg = cfg.fuben2[curLevel]
        end
        levelName = getlocal("tankAdventure_fuben2_title").." "..levelCfg.level
    end
    G_addWrapLb(self.thisNode, ccp(self.dialogWidth/2, self.dialogHeight-64), getlocal("tankAdventure_Lb27",{levelName}), G_getLS(18, 16), self.dialogWidth - 30, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor=ccc3(216, 151, 36)})

    local costNodeY = 175
    local lbColor = ccc3(37, 57, 64)
    local maxNum = 1
    if self.dataTb.raidType == 1 then --主线扫荡 
        local max1 = cfg.gjlimit - tankAdventureVoApi:getLevelLimit()
        local max2 = math.floor(playerVoApi:getGems()/cfg.gjlimitcost)
        maxNum = math.min(max1,max2)
        G_addSp(self.thisNode, ccp(self.dialogWidth/2-85,costNodeY), "resourse_normal_gem.png", {anchorCcp=ccp(0,0.5),scale=0.32})
    else
        local costItem
        if self.dataTb.raidType == 2 then
            costItem = FormatItem({g={{p1=1,index=1}}})[1]
        elseif self.dataTb.raidType == 3 then
            costItem = FormatItem({g={{p2=1,index=1}}})[1]
        end
        maxNum = tankAdventureVoApi:getItemNum(costItem.key)
        if (maxNum < 1) and (tankAdventureVoApi:getFreeNum(self.dataTb.raidType-1) < cfg.fubenkey) then
            self.isFree = true
            maxNum = cfg.fubenkey - tankAdventureVoApi:getFreeNum(self.dataTb.raidType-1)
        else
            G_addSp(self.thisNode, ccp(self.dialogWidth/2-85,costNodeY), costItem.pic, {anchorCcp=ccp(0,0.5),scale=0.32})
        end
    end

    self.costNumLb = G_addLb(self.thisNode, ccp(self.dialogWidth/2-90,costNodeY), "", G_getLS(20, 16), {anchorCcp = ccp(1,0.5), fColor = lbColor})

    self.getItem = FormatItem(levelCfg.re)[1]
    self.getNumLb = G_addLb(self.thisNode, ccp(self.dialogWidth/2+130, costNodeY), "", G_getLS(20, 16), {anchorCcp = ccp(1,0.5), fColor = lbColor})
    G_addSp(self.thisNode, ccp(self.dialogWidth/2+135, costNodeY), self.getItem.pic, {anchorCcp=ccp(0,0.5),scale=0.32})

    self:initSlider(self.thisNode,maxNum,243,1)
    local raidBtn = G_createBotton(self.thisNode, ccp(self.dialogWidth/2, 60), {getlocal("elite_challenge_raid_btn"), G_getLS(20, 18), ccc3(51,51,51)}, "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", function (...)
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                tankAdventureVoApi:updateData(sData.data)
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("super_weapon_challenge_raid_complete"), 30)
                if self.dataTb.raidType == 1 then
                    playerVoApi:setGems(playerVoApi:getGems() - self["curBuyNum1"]*cfg.gjlimitcost)
                    G_dadian2("tankAdv_raidPlayerCount", 1)
                    G_dadian2("tankAdv_raidCount", self["curBuyNum1"])
                end
                eventDispatcher:dispatchEvent("tankAdv.refresh", {})
                if sData.data.reward then
                    FormatItem2(sData.data.reward,false,true,false)
                end
                self:closeNew()
            end
        end	
        if self["curBuyNum1"] > 0 then
            socketHelper:tankAdv_waveFinished(self.dataTb.raidType-1,curLevel,0,1,self["curBuyNum1"],1,socketCallback)
        end

    end, 0.8, -(self.layerNum - 1) * 20 - 3)
end

function tankAdventureRaidSD:initSlider(cell,maxNum,sy,idx)
    local minNum=1
    self["curBuyNum"..idx] = maxNum
    local cfg = tankAdventureVoApi:getCfg()

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self["costLb"..idx] then
            self["curBuyNum"..idx]=count
            self["costLb"..idx]:setString(count)
        end
        if self.dataTb.raidType == 1 then --主线扫荡
            self.costNumLb:setString(getlocal("willLostNums",{count*cfg.gjlimitcost}))
        else
            if self.isFree == true then
                self.costNumLb:setString(getlocal("willLostNums",{getlocal("tankAdventure_Lb30",{count})}))
            else
                self.costNumLb:setString(getlocal("willLostNums",{count}))
            end
        end
        self.getNumLb:setString(getlocal("tankAdventure_Lb28",{count*self.getItem.num}))
    end
    local spBg =CCSprite:createWithSpriteFrameName("ac_lhlj_pro1.png");
    local spPr =CCSprite:createWithSpriteFrameName("ac_lhlj_pro2.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("tankAdventure_raidSlider.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue(maxNum);
    slider:setValue(maxNum);
    slider:setPosition(ccp(230,sy))
    cell:addChild(slider,2)
    slider:setScaleX(0.6)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("tankAdventure_raindMinus.png",touchMinus)
    minusSp:setPosition(60,dy)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    cell:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("tankAdventure_raidAdd.png",touchAdd)
    addSp:setPosition(ccp(self.dialogWidth-170,dy))
    addSp:setAnchorPoint(ccp(0.5,0.5))
    cell:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local bgSp = G_addScale9Sp(cell, ccp(self.dialogWidth-85, dy), "tankAdventure_raidNumBg.png", CCRect(12,12,2,2), CCSizeMake(84, 34), {childNum=1, anchorCcp=ccp(0.5,0.5)})

    local costLb = G_addLb(cell, ccp(G_getPx(bgSp),dy), maxNum, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(37, 57, 64), childNum=2})
    self["costLb"..idx]=costLb
end

function tankAdventureRaidSD:disposeOther() 
    if self.dataTb.useFunc then
        self.dataTb.useFunc()
    end
end

function tankAdventureRaidSD:tick() 
    
end
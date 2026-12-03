-- 程式开发 活动主界面
acCskfDialog=commonDialog:new()

function acCskfDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acCskf/acCskfImages")

    local vo = acCskfVoApi:getAcVo()
    if vo.appear then
        G_ap("public/acCskf/acCskfEff_v"..vo.appear)
    end

    return nc
end

function acCskfDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

-- 刷新红点展示
function acCskfDialog:refreshRedBg()
    
end

-- 获得奖励提示 idTb -- 芯片的唯一id
function acCskfDialog:showRewardTips(rData, idTb, scores)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 12)

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        FormatItem2(rData, true, false)
    end
    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=165, touchNum=8, layerNum=self.layerNum, callFun=bgTouch})

    local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    local bw=G_getW(rBg)
    local bh=G_getH(rBg)

    local sx=G_SW*0.5
    local sy=bh-25
    G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(32,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10, fColor=ccc3(255, 252, 223)})

    local rNum = SizeOfTable(rData)
    local iconW=100
    local iconBeginY=bh-150
    local iconInterval=10
    local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)
    local eachLineNum = 5
    local interVertical = 10
    local scoreTb = scores or {}
    local shopP = acCskfVoApi:getShopPropInfo()

    if rNum > 5 then
        iconW = 80
        iconInterval = 30
        iconBeginY=bh-105

        interVertical = 40
        sxIcon=G_getCenterSx(bw, iconW, 5, iconInterval)
    end

    if rNum > 15 then
        local tvY = 45
        local tvH = 260
        local tvSize = CCSizeMake(bw, tvH)
        local lineNum = math.ceil(rNum)/5
        local cellH = iconW+iconInterval
        local function tvCallBack(handler,fn,index,cel)
            if fn=="numberOfCellsInTableView" then
                return lineNum
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(bw,cellH)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for i = 1, eachLineNum, 1 do
                    local rIndex = index*eachLineNum + i

                    local rInfo = FormatItem(rData[rIndex])[1]
    
                    local uniqueKey = idTb[rIndex]
                    local scoreNum = scoreTb[rIndex]

                    local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
                    showIcon:setAnchorPoint(ccp(0.5, 0.5))
                    local iconY = cellH/2
                    local numRemainder = i%eachLineNum
                    if numRemainder == 0 then
                        numRemainder = 5
                    end
                    local iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                    showIcon:setPosition(ccp(iconX, iconY))
                    showIcon:setTouchPriority(-(self.layerNum-1)*20-9)
            
                    if uniqueKey and uniqueKey ~= 0 then
                        local function showChipsDetail()
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
            
                            mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                        end
                        G_addScale9Sp(cell, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=10, layerNum=self.layerNum, callFun=showChipsDetail})
                        -- 装配程式的标志
                        local cardVo = mechaVoApi:getCardList(uniqueKey)
                        if cardVo and cardVo.equipedPr then
                            local proCfg = mechaVoApi:getPrCfg(cardVo.equipedPr)
                            local equipFlagSp = G_addSp(cell, ccp(iconX, iconY-iconW/2), "mechaCR_proEquip"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=3})
                        end
                    end
                    
                    cell:addChild(showIcon, 1)

                    -- 橙色品质的芯片需要加流光
                    local cfg = mechaVoApi:getCardCfg(rInfo.key)
                    if cfg and cfg.quality >= 4 then
                        G_addOneEff(cell, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    end
            
                    local numLb=G_addLb(cell, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})

                    -- 获得的积分值
                    local lbBg = G_addSp(cell, ccp(showIcon:getPositionX(), showIcon:getPositionY()-iconW/2-5), "newUI_label_blackBg1.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=2})

                    local itemSp1, iconScale = G_getItemIcon(shopP, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
                    itemSp1:setTouchPriority(-(self.layerNum-1)*20-9)
                    itemSp1:setAnchorPoint(ccp(1, 0.5))
                    itemSp1:setPosition(ccp(G_getW(lbBg)/2, G_getH(lbBg)/2))
                    lbBg:addChild(itemSp1, 1)

                    local scoreStr = "+"..scoreNum
                    G_addLb(lbBg, ccp(G_getW(lbBg)/2, G_getH(lbBg)/2), scoreStr, G_getLS(18, 16), {anchorCcp=ccp(0, 0.5), childNum=2})
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded" then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-11)
        tv:setMaxDisToBottomOrTop(100)
        tv:setPosition(0, tvY)
        rBg:addChild(tv, 2)

        G_addScale9Sp(rBg, ccp(0, 0), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(bw, bh), {anchorCcp=ccp(0, 0), childNum=1, opacity=0, touchNum=6, layerNum=self.layerNum})

        -- 防止点穿
        local touchBlockTop=G_addScale9Sp(rBg, ccp(bw/2, tvY+tvSize.height), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=12, callFun=bgTouch})
        local touchBlockBottom=G_addScale9Sp(rBg, ccp(bw/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=12, callFun=bgTouch})
    else

        for k, v in pairs(rData) do
            local rInfo = FormatItem(v)[1]
    
            local uniqueKey = idTb[k]
            local scoreNum = scoreTb[k]

            local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
            showIcon:setAnchorPoint(ccp(0.5, 0.5))
            local iconX = sxIcon+(k-1)*(iconW+iconInterval)
            local iconY = iconBeginY
            if rNum > 5 then
                local numRemainder = k%eachLineNum
                local numQuotient = math.ceil(k/eachLineNum)
                if numRemainder == 0 then
                    numRemainder = 5
                end
                iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                iconY = iconBeginY - (numQuotient - 1) * (interVertical+iconW)
            end
            showIcon:setPosition(ccp(iconX, iconY))
            showIcon:setTouchPriority(-(self.layerNum-1)*20-9)
    
            if uniqueKey and uniqueKey ~= 0 then
                local function showChipsDetail()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
    
                    mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                end
                G_addScale9Sp(rBg, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=10, layerNum=self.layerNum, callFun=showChipsDetail})
                -- 装配程式的标志
                local cardVo = mechaVoApi:getCardList(uniqueKey)
                if cardVo and cardVo.equipedPr then
                    local proCfg = mechaVoApi:getPrCfg(cardVo.equipedPr)
                    local equipFlagSp = G_addSp(rBg, ccp(iconX, iconY-iconW/2), "mechaCR_proEquip"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=3})
                end
            end
            
            rBg:addChild(showIcon, 1)

            -- 橙色品质的芯片需要加流光
            local cfg = mechaVoApi:getCardCfg(rInfo.key)
            if cfg and cfg.quality >= 4 then
                G_addOneEff(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
    
            local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
            -- 获得的积分值
            local lbBg = G_addSp(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()-iconW/2-5), "newUI_label_blackBg1.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=2})
            
            local itemSp1, iconScale = G_getItemIcon(shopP, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
            itemSp1:setTouchPriority(-(self.layerNum-1)*20-9)
            itemSp1:setAnchorPoint(ccp(1, 0.5))
            itemSp1:setPosition(ccp(G_getW(lbBg)/2, G_getH(lbBg)/2))
            lbBg:addChild(itemSp1, 1)

            local scoreStr = "+"..scoreNum
            G_addLb(lbBg, ccp(G_getW(lbBg)/2, G_getH(lbBg)/2), scoreStr, G_getLS(18, 16), {anchorCcp=ccp(0, 0.5), childNum=2})
            -- local scoreStr = getlocal("accessory_addAtt", {shopP.name, scoreNum})
            -- G_addLb(lbBg, ccp(G_getW(lbBg)/2, G_getH(lbBg)/2), scoreStr, G_getLS(18, 16), {anchorCcp=ccp(0.5, 0.5), childNum=2})
        end
    
    end

    G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
end

function acCskfDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    
    local function realShow()
        self:initContent()
        self:refreshRedBg()

        if mechaVoApi:checkOpen() == true then
            local function reqMechaCall()
            end
            mechaVoApi:requestInitData(reqMechaCall)
        end
    end
    acCskfVoApi:requestInitData(realShow)
end

function acCskfDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acCskfDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end

    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acCskfDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acCskfDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acCskfDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acCskfTab1:new()
        elseif(tabType==2)then
            tab=acCskfTab2:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1, 2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acCskfDialog:tick()
    if acCskfVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acCskfDialog:update()
    
end

function acCskfDialog:dispose()
    G_rp("public/acCskf/acCskfImages")
    local vo = acCskfVoApi:getAcVo()
    if vo.appear then
        G_rp("public/acCskf/acCskfEff_v"..vo.appear)
    end

    self.layerNum = nil

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end


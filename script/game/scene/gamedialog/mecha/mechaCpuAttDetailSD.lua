
-- 灭世机甲 单个方案所有芯片属性总览小界面
mechaCpuAttDetailSD=newSmallDialog:new()

function mechaCpuAttDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- G_ap("public/mecha/mechaImage_plan")
    return nc
end

function mechaCpuAttDetailSD:dispose()
    -- G_rp("public/mecha/mechaImage_plan")
end

function mechaCpuAttDetailSD:initOtherParams(params)
    if params.planId then
        self.planId = params.planId -- 1：选择 2：编辑
    end
end

function mechaCpuAttDetailSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)

    self.contentBg = CCLayer:create()
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg)

    local addH = 0
    local equipedPr = {}
    if mechaVoApi:checkPrSwitchOpen() == true then
        -- 当前方案装配的程式信息
        for i=1,4,1 do 
            local id = mechaVoApi:getCpuInfoByPlanId(self.planId, i)
            if id then
                local vo = mechaVoApi:getCardList(id)
                if vo and vo.equipedPr then
                    table.insert(equipedPr, vo.equipedPr)
                end
            end
        end
        addH = addH + math.ceil((#equipedPr)/2)*40
    end

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png",CCRect(9,9,2,2),function()end)
    topBg:setContentSize(CCSize(self.dialogWidth - 4, 140+addH))
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
    self.contentBg:addChild(topBg)

    local cpuBgSp = mechaVoApi:getPlanCpuColorGroup(self.planId, topBg, ccp(65,G_getH(topBg)-70), self.layerNum, nil, nil, nil, 1, true)
    local posX = G_getPx(cpuBgSp)+G_getW(cpuBgSp)/2+20
    local powerLb = G_addWrapLb(topBg, ccp(posX,G_getPy(cpuBgSp)+G_getH(cpuBgSp)/2+15), getlocal("warAirShip_streng_qd",{mechaVoApi:getPlanPower(self.planId)}), G_t4, G_getW(topBg)-posX, {fColor=G_newGoldColor,anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
    self.cpuId = mechaVoApi:getCpuIdByPlanId(self.planId)
    local cpuDescStr
    if self.cpuId then
        cpuDescStr = mechaVoApi:getCpuDesc(self.cpuId)
    else
        cpuDescStr = getlocal("mecha_cpu_noEquip")
    end
    local descLb = G_addWrapLb(topBg, ccp(G_getPx(powerLb),G_getPy(powerLb)-G_getH(powerLb)-15), cpuDescStr, G_getLS(20,16), G_getW(powerLb), {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
    if #equipedPr > 0 then
        local beginY = descLb:getPositionY()-G_getH(descLb)-14
        for i = 1, #equipedPr, 1 do
            local showInfo = mechaVoApi:getPrShowInfo(equipedPr[i])
            local function showProInfo()
                if self.infoBg then
                    self.infoBg:removeFromParentAndCleanup(true)
                    self.infoBg = nil
                end

                local function closeInfo()
                    if self.infoBg then
                        self.infoBg:removeFromParentAndCleanup(true)
                        self.infoBg = nil
                    end
                end

                self.infoBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=3,layerNum=self.layerNum, touchNum=5, callFun=closeInfo, opacity=0})

                local descBg = G_addSp_noPlist(self.infoBg, "public/mecha/mechaCR_infoBg.png", ccp(G_getW(self.infoBg)/2, G_getH(self.infoBg)/2+50), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=6})
                local descStr = showInfo.desc
                G_addLabelView(descBg, self.layerNum, ccp(35, 15), CCSizeMake(G_getW(descBg)-70, G_getH(descBg)-30), descStr, {fontsize=22, lbType="left", verticalTextAlignment=kCCVerticalTextAlignmentTop, touchNum=7})
            end
            local proCfg = mechaVoApi:getPrCfg(equipedPr[i])
            local nameBgX = i%2 == 1 and G_getW(topBg)/2-100 or G_getW(topBg)/2+100
            local nameBgY = i/2 <= 1 and beginY or (beginY - 40)
            local prNameBg = G_addSp(topBg, ccp(nameBgX,nameBgY), "mechaCR_titleBg"..proCfg.quality..".png", {layerNum=self.layerNum, anchorCcp=ccp(0.5, 1), childNum=1, touchNum=4, callFun=showProInfo, scale=0.9})
            local lbColor = proCfg.quality == 3 and ccc3(255, 255, 255) or ccc3(255, 252, 218)
            local prNameLb = G_addWrapLb(prNameBg, ccp(G_getW(prNameBg)/2, 25), showInfo.name, G_getLS(20,16), G_getW(prNameBg),{anchorCcp=ccp(0.5,0.5),lbType="center",fColor = lbColor})
        end
    end
    self.tvHeight = G_getPy(topBg) - G_getH(topBg) - 15 - 15

    self:initLayer(self.contentBg)
end

function mechaCpuAttDetailSD:initLayer()
    local cellHeight = G_getLS(40, 60)
    local attTmp = mechaVoApi:getPlanTotalAtt(self.planId)
    -- print(G_Json.encode(attTmp))
    local attTb = mechaVoApi:formatPlanAtt(attTmp)
    local rowNum = 2
    local cellNum = math.ceil(SizeOfTable(attTb) / rowNum)
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.dialogWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for i=1,rowNum,1 do
                local cellIdx = idx*rowNum + i
                local v = attTb[cellIdx]
                if v then
                    local attNameLb = G_addWrapLb(cell, ccp(30+(i-1)*self.dialogWidth/2,cellHeight/2), v[1], G_getLS(20,16), 135, {fColor=G_newGoldColor,anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                    local attValueLb = G_addWrapLb(cell, ccp(G_getPx(attNameLb)+G_getW(attNameLb)+5,G_getPy(attNameLb)), v[2], G_getLS(20,16), 100, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                end
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,self.tvHeight),nil)
    self.tv:setPosition(0,15)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv)

    if cellNum < 1 then
        G_addWrapLb(self.contentBg, ccp(self.dialogWidth/2,15+self.tvHeight/2), getlocal("tactical_pos_addAtt_no"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end



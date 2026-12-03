
-- 装备大师 进化科技学习小界面
superEquipMasterUpTechSD=newSmallDialog:new()

function superEquipMasterUpTechSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.operateFlag = nil -- 是否学习科技了

    G_ap("public/superEquip/seMasterUpTechEffImage")
    return nc
end

function superEquipMasterUpTechSD:disposeOther()
    if self and self.operateFlag == true and self.parent then
        if self.parent.refreshTechPercent then
            self.parent:refreshTechPercent()
        end
        if self.parent.refreshPropNumLb then
            self.parent:refreshPropNumLb()
        end
        eventDispatcher:dispatchEvent("seMaster.main.refresh")
    end
    G_rp("public/superEquip/seMasterUpTechEffImage")
end

function superEquipMasterUpTechSD:initOtherParams(params)
    if params and params.masterId then
        self.masterId = params.masterId
    end
end

function superEquipMasterUpTechSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function superEquipMasterUpTechSD:initLayer(layer)
    local cellWidth = self.conW-10
    local cellHeight = 130
    local dataList = superEquipVoApi:getMasterUpCfg("tech")
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            local techStatus = superEquipVoApi:getMasterUpTechStatus(cellData.index, self.masterId)

            local bg = G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "seMasterUp_techCellBg"..cellData.type..".png", {noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=1, isGray=techStatus==0})

            local lvBgSp = G_addSp(bg, ccp(70, G_getH(bg)/2), "seMasterUp_techLvBg.png", {noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=1, isGray=techStatus==0})
            lvBgSp:setScale(G_getH(bg)/G_getH(lvBgSp))

            local lvLb = GetBMLabel("lv"..cellData.lv,"public/superEquip/fnt/seMasterUp_percent.fnt",20)
            lvLb:setAnchorPoint(ccp(0.5,0.5))
            lvLb:setPosition(G_getPx(lvBgSp), G_getPy(lvBgSp))
            if techStatus == 0 then
                lvLb:setColor(ccc3(155, 155, 155))
            end
            bg:addChild(lvLb,2)

            local descLb = G_addWrapLb(bg, ccp(G_getW(bg)-15, G_getH(bg)-15), superEquipVoApi:getMasterUpTechDesc(cellData.index), G_getLS(20,16), 370,{anchorCcp=ccp(1,1),lbType="right",lbTypeV="top", childNum=1})
            
            -- 前一个科技未学习，则本科技不能解锁
            if cellData.index > 1 and superEquipVoApi:getMasterUpTechStatus(cellData.index - 1, self.masterId) ~= 2 then
                techStatus = 100
            end

            if techStatus == 1 then -- 可学习

                G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "seMasterUp_select.png", {noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=20})

                local function clickStudyHandler()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function rCallBack()
                            self.operateFlag = true
                            local function refreshHandler()
                                if listTv then
                                    G_showLoginLoading(10,false)
                                    local recordPoint = listTv:getRecordPoint()
                                    listTv:reloadData()
                                    listTv:recoverToRecordPoint(recordPoint)
                                    G_cancleLoginLoading()
                                end
                            end
                            G_addOneEff(bg, getCenterPoint(bg), 20, "seMasterUp_techEff_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, isOne=true, callBack=refreshHandler, scale=2})
                        end
                        superEquipVoApi:requestMasterTechStudy(rCallBack,self.masterId,cellData.index)
                    end
                end
                local btnItem, btnMenu = G_addBtn(bg, self.layerNum, ccp(0,0), getlocal("activity_junshijiangtan_tab1_title"), "newUI_btn6.png","newUI_btn6.png", clickStudyHandler, {anchorCcp=ccp(1,0), touchNum=3, useBtn6=true})
                btnItem:setPosition(G_getPx(descLb), 15)
                
                local techCfg = superEquipVoApi:getMasterUpCfg("tech")[cellData.index]
                if techCfg then
                    local costPropTb = FormatItem(techCfg.r, nil, true)
                    local posXTb = G_getIconSequencePosx(1,60,150,#costPropTb)
                    local iconWidth = 35
                    for k, v in pairs(costPropTb) do
                        local costIconSp = G_addItem(bg, self.layerNum, ccp(posXTb[k],G_getPy(btnItem)+G_getH(btnItem)-2), iconWidth, v, {anchorCcp=ccp(0,1), touchNum=3, isShowNum=false, isNoBg=true, childNum=1})
                        local costNumLb = G_addWrapLb(bg, ccp(G_getPx(costIconSp)+iconWidth/2, G_getPy(costIconSp)-iconWidth), v.num, 20, 60,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=1})
                        
                        if bagVoApi:getItemNumId(v.id) < v.num then
                            costNumLb:setColor(G_ColorRedFlower)
                            btnItem:setEnabled(false)
                        end
                    end
                end
            else
                local promptStr = getlocal("seMasterUp_techPrompt", {cellData.lv}) 
                if techStatus == 2 then
                    promptStr = getlocal("player_army_used")
                elseif techStatus == 100 then
                    promptStr = getlocal("seMasterUp_techPrompt2")
                end
                local fColor = techStatus == 2 and G_ColorEquipGreen or G_ColorRedFlower
                G_addWrapLb(bg, ccp(G_getPx(descLb), 15), promptStr, G_getLS(20,16), 370,{anchorCcp=ccp(1,0),lbType="right",lbTypeV="bottom", childNum=1, fColor=fColor})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end



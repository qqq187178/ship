
-- 灭世机甲 芯片方案装配小界面
mechaPlanEquipSD=newSmallDialog:new()

function mechaPlanEquipSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/mecha/mechaImage_plan")
    return nc
end

function mechaPlanEquipSD:dispose()
    G_rp("public/mecha/mechaImage_plan")
end

function mechaPlanEquipSD:initOtherParams(params)
    if params.showType then
        self.showType = params.showType -- 1：选择 2：编辑
    end
    if params.mechaId then
        self.mechaId = params.mechaId -- 当前选择的机甲id
    end
end

function mechaPlanEquipSD:initContent()
    self:initLayer(self.contentBg)
    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)+60}, 5}

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.showType == 1 then -- 前往编辑
            mechaVoApi:showCpuDialog(self.layerNum, mechaVoApi:getMechaEquipPlan(self.mechaId))
            self:close()
        elseif self.showType == 2 then -- 添加方案
            local function requestCallBack( ... )
                self:refreshTv(true)
            end
            mechaVoApi:requestPlanOperate(requestCallBack,2)
        end
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2,35), getlocal("mecha_cpu_planBtn"..(2+self.showType)), "newUI_btn4.png","newUI_btn4.png", clickHandler, {touchNum=6,anchorCcp=ccp(0.5,0.5),childNum=1})
end

function mechaPlanEquipSD:refreshTv(addFlag)
    if self:checkCanRefresh() == false then
        do return end
    end
    G_showLoginLoading()
    self.dataList = mechaVoApi:getPlanList()
    self.cellNum = SizeOfTable(self.dataList)
    self.noDataLb:setVisible(self.cellNum<1)
    local recordPoint=self.tv:getRecordPoint()
    if addFlag then
        if self.cellNum > 2 then
            local width = self.cellNum * self.cellWidth
            recordPoint.x = - (width - self.tvWidth)
        else
            recordPoint.x = 0
        end
    end
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    G_cancleLoginLoading()
end

function mechaPlanEquipSD:initLayer(layer)
    self.cellWidth = 219
    self.tvWidth = self.conW-10
    local cellHeight = self.conH-80
    self.dataList = mechaVoApi:getPlanList()
    self.cellNum = SizeOfTable(self.dataList)
    self.tv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local planId = idx + 1
            local cellData = self.dataList[planId]

            local function checkTvScroll()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("mecha_plan_cellBg.png",CCRect(0,150,211,2),function()end)
            cellBg:setContentSize(CCSize(self.cellWidth-8, cellHeight-70))
            cellBg:setAnchorPoint(ccp(0.5, 1))
            cellBg:setPosition(self.cellWidth/2, cellHeight-4)
            cell:addChild(cellBg)
            
            local bgWidth = G_getW(cellBg)
            local bgHeight = G_getH(cellBg)

            local titleLb = G_addWrapLb(cellBg, ccp(15,bgHeight-14), getlocal("mecha_plan_name",{planId}), G_getLS(20,16), bgWidth-75, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})

            local function clickHandler(tag)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if checkTvScroll() == false then
                    do return end
                end
                if tag == 11 then -- 删除方案
                    local function confirm( ... )
                        local function requestCallBack( ... )
                            G_showTipsDialog(getlocal("alliance_successfulOperation"))
                            self:refreshTv(true)
                            eventDispatcher:dispatchEvent("mecha.cpu.refresh",{oType="plan", deleteId=planId})
                        end
                        mechaVoApi:requestPlanOperate(requestCallBack,3,planId)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("mecha_cpu_prompt8"),nil,self.layerNum+1)
                elseif tag == 12 then
                    if self.showType == 1 then -- 选择
                        if mechaVoApi:getMechaEquipPlan(self.mechaId) == planId then
                            self:close()
                            do return end
                        end
                        local function requestCallBack( ... )
                            G_showTipsDialog(getlocal("mecha_cpu_prompt9"))
                            self:close()
                            eventDispatcher:dispatchEvent("mecha.main.refresh",{oType="plan"})
                        end
                        mechaVoApi:requestPlanOperate(requestCallBack,1,planId,self.mechaId)
                    elseif self.showType == 2 then -- 编辑
                        self:close()
                        eventDispatcher:dispatchEvent("mecha.cpu.refresh",{oType="plan", plan=planId})
                    end
                elseif tag == 13 then
                    mechaVoApi:showCpuAttDetailSD(self.layerNum+1,self,planId)
                end
            end
            local delItem, btnMenu = G_addBtn(cellBg, self.layerNum, ccp(0,0), nil, "mecha_plan_deleteBtn.png","mecha_plan_deleteBtn.png", clickHandler, {anchorCcp=ccp(0,0),childNum=3,touchNum=3})
            delItem:setAnchorPoint(ccp(1,0.5))
            delItem:setPosition(bgWidth-5, G_getPy(titleLb))
            delItem:setTag(11)

            if self.showType == 1 then
                delItem:setEnabled(false)
                delItem:setVisible(false)
            end

            local selectItem = GetButtonItem6("newUI_btn5.png",clickHandler,getlocal("mecha_cpu_planBtn"..self.showType),G_getLS(20,16)/0.8)
            selectItem:setAnchorPoint(ccp(0.5,1))
            selectItem:setPosition(bgWidth/2,-10)
            btnMenu:addChild(selectItem)
            selectItem:setScale(0.8)
            selectItem:setTag(12)

            local cpuBg = mechaVoApi:getPlanCpuColorGroup(planId, cellBg, ccp(bgWidth/2, bgHeight-70), nil,nil,nil,nil,nil,true)
            local cpuId = mechaVoApi:getCpuIdByPlanId(planId)
            local cpuNameStr = getlocal("mecha_cpu_noEquip")
            if cpuId then
                cpuNameStr = mechaVoApi:getCpuName(mechaVoApi:getCpuIdByPlanId(planId))
            end
            G_addWrapLb(cellBg, ccp(bgWidth/2,G_getPy(cpuBg)-G_getH(cpuBg)/2-5), cpuNameStr, G_getLS(20,16), bgWidth-20, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
            local powerLb = G_addWrapLb(cellBg, ccp(10,bgHeight-150), getlocal("warAirShip_streng_qd",{mechaVoApi:getPlanPower(planId)}), G_getLS(20,16), bgWidth-60, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
            local detailItem = GetButtonItem6("new_info_btn.png",clickHandler)
            detailItem:setAnchorPoint(ccp(1,0.5))
            detailItem:setPosition(bgWidth-5,G_getPy(powerLb)-G_getH(powerLb)/2)
            btnMenu:addChild(detailItem)
            detailItem:setTag(13)

            local posY = G_getPy(powerLb)-G_getH(powerLb)-30
            if cpuId then
                local attTb = mechaVoApi:formatPlanAtt(mechaVoApi:getPlanTotalAtt(planId))
                for k = 1, G_getLS(4,3), 1 do -- 多语言显示3行
                    local v = attTb[k]
                    if v then
                        local attNameLb = G_addWrapLb(cellBg, ccp(10,posY), v[1], G_getLS(18,16), (bgWidth-25)/2+20, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
                        local attValueLb = G_addWrapLb(cellBg, ccp(bgWidth-10,G_getPy(attNameLb)-G_getH(attNameLb)/2), v[2], G_getLS(19,16), (bgWidth-25)/2-20, {anchorCcp=ccp(1,0.5), childNum=3, lbType="left", lbTypeV="center"})
                        posY = G_getPy(attNameLb) - G_getH(attNameLb) - 10
                    end
                end
                if #attTb < 1 then
                    G_addWrapLb(cellBg, ccp(bgWidth/2,posY/2+30), getlocal("tactical_pos_addAtt_no"), G_getLS(20,16), bgWidth-40, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
                end
            else
                G_addWrapLb(cellBg, ccp(bgWidth/2,posY/2+30), getlocal("tactical_pos_addAtt_no"), G_getLS(20,16), bgWidth-40, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
            end

            local mid = mechaVoApi:getPlanEquipMecha(planId)
            if mid ~= nil then
                local mechaSp = G_addSp(cellBg, ccp(bgWidth/2, 20), "mecha_plan_mecha_"..mid..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.tvWidth,cellHeight),nil)
    self.tv:setPosition(5,75)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setMaxDisToBottomOrTop(50)
    layer:addChild(self.tv)

    self.noDataLb = G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH/2), getlocal("mecha_cpu_noPlan"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    self.noDataLb:setVisible(self.cellNum<1)
end



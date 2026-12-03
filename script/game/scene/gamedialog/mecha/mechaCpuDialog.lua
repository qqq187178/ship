
-- 灭世机甲 研究所 芯片组界面
mechaCpuDialog=commonDialog:new()

function mechaCpuDialog:new(defaultPlanId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.oneRowNum = 6 -- 一行显示几个
    nc.planId = defaultPlanId or 1 -- 当前选中的方案
    nc.tabIdx = 5 -- 当前选中的背包页签
    nc.tabTvTb = {} -- 每个页签的tableview
    nc.tabTvNumTb = {} -- 每个tableview的cell行数
    nc.tabDataList = {} -- 每个页签的数据列表
    nc.attIndexList = {} -- 当前选择的属性排序
    nc.filterColorList = {} -- 当前选择的品质筛选
    nc.noDataLb = {}
    nc.operateFlag = nil

    G_ap("public/mecha/mechaImage_cpu")
    G_ap("public/mecha/mechaImage_cpu2")
    return nc
end

function mechaCpuDialog:dispose()
    G_displayAllCommonDialog()
    eventDispatcher:removeEventListener("mehca.cpu.refresh",self.refreshListener)

    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("mecha.main.refresh",{oType="plan"})
    end

    G_rp("public/mecha/mechaImage_cpu")
    G_rp("public/mecha/mechaImage_cpu2")
    G_rj("public/mecha/mecha_cpuTopBg.jpg")

    self = nil
end

function mechaCpuDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function mechaCpuDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_cpuTopBg.jpg", ccp(G_SW/2,G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})

    local topPosY = G_SH - 112
    local paramTb = {nil,{mechaVoApi:getCfg("chipsetNum")}}
    local iNum = 7
    if mechaVoApi:checkPrSwitchOpen() == true then
        iNum = 9
    end
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, topPosY), iNum, "mecha_cpu_info_",{touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=3})

    local curNum, maxNum = mechaVoApi:getCardNumAndMax()
    local numLb = G_addLb(self.contentBg, ccp(25,topPosY), getlocal("ac_redbagback_lb3",{curNum, maxNum}), G_t5, {anchorCcp=ccp(0,0.5), childNum=3})
    local numBgSp = G_addSp(self.contentBg, ccp(G_getPx(numLb)-7, G_getPy(numLb)), "item_numBg.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
    numBgSp:setFlipX(true)
    numBgSp:setScale(1.1)

    local function clickPlanHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        mechaVoApi:showCpuPlanEquipSD(self.layerNum+1,self,2)
    end
    local planBg = G_addSp(self.contentBg, ccp(G_SW/2,topPosY), "mecha_cpuPlanBg.png", {callFun=clickPlanHandler,anchorCcp=ccp(0.5, 0.5),childNum=1,layerNum=self.layerNum,touchNum=6})
    G_addSp(planBg, ccp(G_getW(planBg)-5, G_getH(planBg)/2), "mecha_cpuPlanSp.png", {callFun=clickPlanHandler,anchorCcp=ccp(0,0.5), childNum=1,layerNum=self.layerNum,touchNum=6})
    self.planNameLb = G_addWrapLb(planBg, ccp(5,G_getH(planBg)/2), getlocal("mecha_plan_name",{self.planId}), G_getLS(23,18), G_getW(planBg)-10, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})
    self.mechaNameLb = G_addWrapLb(planBg, ccp(G_getW(planBg)/2,-15), "", G_getLS(23,20), 275, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
    if mechaVoApi:getPlanEquipMecha(self.planId) then
        self.mechaNameLb:setString(getlocal("mecha_plan_equip",{mechaVoApi:getMechaNameStr(mechaVoApi:getPlanEquipMecha(self.planId))}))
    end

    local function clickAttHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        mechaVoApi:showCpuAttDetailSD(self.layerNum+1,self,self.planId)
    end
    local overviewSp = G_addSp(self.contentBg, ccp(G_SW-50, topPosY-80), "mecha_funcBtn_8.png", {callFun=clickAttHandler,anchorCcp=ccp(0.5, 0.5),childNum=1,layerNum=self.layerNum,touchNum=6})

    -- 程式图鉴
    if mechaVoApi:checkPrSwitchOpen() == true then
        local function showProBook()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            mechaVoApi:showProBookSD(self.layerNum+1)
        end
        G_addBtn(self.contentBg, self.layerNum, ccp(overviewSp:getPositionX(), overviewSp:getPositionY()-G_getH(overviewSp)/2 - 10), "", "adj_icon_book.png","adj_icon_book.png", showProBook, {anchorCcp=ccp(0.5,1),touchNum=6})
    end


    local function clickSaleHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function operateCallBack()
            -- 分解之后，需要刷新所有页签的数据
            self:resetData()
            self:refreshBagTv()
        end
        local tmp = mechaVoApi:getAllCard()
        if #tmp < 1 then
            G_showTipsDialog(getlocal("mecha_cpu_prompt5"))
            do return end
        end
        mechaVoApi:showCpuCardSaleSD(self.layerNum+1,self,operateCallBack)
    end
    local saleBtn, saleMenu = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW*0.5, 40), getlocal("mecha_cpu_btn1"), "newUI_btn5.png","newUI_btn5.png", clickSaleHandler, {anchorCcp=ccp(0.5,0.5),touchNum=6,childNum=4})

    -- 芯片商人
    if mechaGameVoApi:checkOpen(false) == true then
        saleMenu:setPositionX(G_SW*0.5-120)

        local function clickShopHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function showDialog()
                mechaGameVoApi:showShopDialog(self.layerNum+1)
            end
            mechaGameVoApi:requestInit(showDialog, 1)
        end
        G_addBtn(self.contentBg, self.layerNum, ccp(G_SW*0.5+120, 40), getlocal("mechaGame_btn_shop"), "newUI_btn4.png","newUI_btn4.png", clickShopHandler, {anchorCcp=ccp(0.5,0.5),touchNum=6,childNum=4})
    end

    -- local function clickExchangeHandler()
    --     if G_checkClickEnable()==false then
    --         do return end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)

    -- end
    -- G_addBtn(self.contentBg, self.layerNum, ccp(G_SW*0.7, 40), getlocal("mecha_cpu_btn2"), "newUI_btn4.png","newUI_btn4.png", clickExchangeHandler, {anchorCcp=ccp(0.5,0.5),childNum=4})

    self:initCpu()
    self:initBag()

    local function refreshListener(event,data)
        if self:checkCanRefresh() and data then
            if data.oType == "plan" then
                -- 删除当前展示的方案，则默认显示第1套方案
                if data.deleteId == self.planId then
                    self.planId = 1
                    self:refreshPlan()
                    self.operateFlag = true
                elseif data.plan ~= nil then
                    self.planId = data.plan
                    self:refreshPlan()
                end
            elseif data.oType == "bag" then
                self:refreshBagTv(data.tabIdx, true)
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("mecha.cpu.refresh",refreshListener)
end

function mechaCpuDialog:initCpu()
    local posX, posY = G_SW/2-4.5, G_SH-384.5
    local posTb = {ccp(posX-150,posY+140), ccp(posX+150,posY+140), ccp(posX-150,posY-140), ccp(posX+150,posY-140), ccp(posX,posY)}
    self.cardSpTb = {}

    local function operateCallBack(targetPos)
        self.operateFlag = true
        self:refreshCpu(targetPos)
        self:refreshBagTv()
    end
    
    local function clickCpuHandler(p1,p2,tag)
        local idx = tag - 10
        local id = mechaVoApi:getCpuInfoByPlanId(self.planId, idx)
        if tonumber(id) ~= nil then                
            mechaVoApi:showCpuCoreSD(self.layerNum+1,self,self.planId,tonumber(id),operateCallBack)
        elseif id ~= nil then
            mechaVoApi:showCpuCardSD(self.layerNum+1,self,id,operateCallBack,self.planId,nil,self.tabIdx)
        end
        self:bagTabClick(idx)
    end
    -- 1~4为芯片号位，5为核心
    for k = 1, 5, 1 do
        local bgSp = G_addSp(self.contentBg, posTb[k], "mecha_cardBg.png", {tag=10+k, callFun=clickCpuHandler, layerNum=self.layerNum, touchNum=5, anchorCcp=ccp(0.5,0.5), childNum=8-k})
        table.insert(self.cardSpTb,bgSp)
        if k == 5 then
            bgSp:setOpacity(0)
        elseif k == 2 then
            bgSp:setFlipX(true)
        elseif k == 3 then
            bgSp:setFlipY(true)
        elseif k == 4 then
            bgSp:setFlipX(true)
            bgSp:setFlipY(true)
        end
        if k == 5 then
            G_addOneEff(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)/2), 10, "mecha_cpu_effLine", {scale=2,delay=0.15,childNum=-1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
    end
    self:refreshCpu(nil,true)
end

function mechaCpuDialog:refreshCpu(targetPos,initFlag)
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end
    if targetPos == 5 and initFlag ~= true then
        -- 更换cpu，需要刷新所有页签的数据
        self:resetData()
    end
    local function refreshHandler(pos)
        if self.cardSpTb[pos] then
            local id = mechaVoApi:getCpuInfoByPlanId(self.planId, pos)
            if initFlag ~= true and id ~= nil then
                G_addOneEff(self.cardSpTb[pos], ccp(G_getW(self.cardSpTb[pos])/2, G_getH(self.cardSpTb[pos])/2), 7, "mecha_cpu_effEquip", {scale=(pos==5) and 1 or 0.7,isOne=true,delay=0.1,childNum=10,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
            local sp = tolua.cast(self.cardSpTb[pos]:getChildByTag(999),"LuaCCSprite")
            if sp then
                sp:removeFromParentAndCleanup(true)
                sp = nil
            end
            if id then
                local iconSp = pos == 5 and mechaVoApi:getCpuSp(id) or mechaVoApi:getCardSp(id)
                iconSp:setPosition(getCenterPoint(self.cardSpTb[pos]))
                iconSp:setTag(999)
                self.cardSpTb[pos]:addChild(iconSp, 1)
            end
        end
    end
    if targetPos and targetPos < 5 then -- 按位置刷新芯片
        refreshHandler(targetPos)
    else -- 刷新所有位置
        for k = 5, 1, -1 do
            refreshHandler(k)
        end
    end
end

function mechaCpuDialog:initBag()

    self.bagBg = G_addScale9Sp(self.contentBg, ccp(G_SW/2,0), "mecha_cpuBagBg.png", CCRect(0, 70, 640, 10), CCSizeMake(640, G_SH-620), {anchorCcp=ccp(0.5,0), childNum=3, opacity=255})  
    self.bagW = G_getW(self.bagBg)
    self.bagH = G_getH(self.bagBg)
    self.tvLayerTb = {}
    local tabNum = 5

    self.smallTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if tag < 100 then
            self:bagTabClick(tag-10)
        else
            if self.tabIdx == 5 then
                G_showTipsDialog(getlocal("mecha_cpu_prompt6"))
                do return end
            end
            if tag == 101 then -- 按属性筛选
                local function operateCallBack(attIndexTb)
                    self.attIndexList = attIndexTb
                    self:refreshBagTv(self.tabIdx)
                end
                mechaVoApi:showCardFilterSelectSD(self.layerNum+1,self,1,operateCallBack,self.attIndexList)
            else
                local function operateCallBack(colorTb)
                    self.filterColorList = colorTb
                    self:refreshBagTv(self.tabIdx)
                end
                -- 按品质筛选
                mechaVoApi:showCardFilterSelectSD(self.layerNum+1,self,2,operateCallBack,self.filterColorList)
            end
        end
    end

    local pic1,pic2="mecha_cpuTabBg1.png","mecha_cpuTabBg2.png"
    local posXTb = G_getIconSequencePosx(1,80,0,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local selectN = CCSprite:createWithSpriteFrameName(pic1)
        local selectS = CCSprite:createWithSpriteFrameName(pic2)
        local selectD = CCSprite:createWithSpriteFrameName(pic2)
        G_addSp(selectN, ccp(G_getW(selectN)/2, G_getH(selectN)/2), "mecha_cpuTab_"..k.."1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addSp(selectS, ccp(G_getW(selectS)/2, G_getH(selectS)/2), "mecha_cpuTab_"..k.."2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addSp(selectD, ccp(G_getW(selectD)/2, G_getH(selectD)/2), "mecha_cpuTab_"..k.."2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0,0))
        tabItem:setPosition(k == 5 and posXTb[1] or posXTb[k+1],self.bagH-G_getH(selectN))
        tabItem:setTag(k+10)
        tabItem:setEnabled(k~=self.tabIdx)
        tabArray:addObject(tabItem)

        self.smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bagBg:addChild(tabMenu,1)

    local sortAttItem = GetButtonItem6("mecha_cardSort1.png", onClickTab)
    sortAttItem:setAnchorPoint(ccp(1,0.5))
    sortAttItem:setPosition(G_getW(self.bagBg)-90,G_getH(self.bagBg)-28.5)
    tabMenu:addChild(sortAttItem)
    sortAttItem:setTag(101)

    local sortColorItem = GetButtonItem6("mecha_cardSort2.png", onClickTab)
    sortColorItem:setAnchorPoint(ccp(1,0.5))
    sortColorItem:setPosition(G_getW(self.bagBg)-5,sortAttItem:getPositionY())
    tabMenu:addChild(sortColorItem)
    sortColorItem:setTag(102)

    onClickTab(15)
end

function mechaCpuDialog:initHandler(k)
    if self.tvLayerTb[k] == nil then
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(self.bagW,self.bagH-60))
        layer:setAnchorPoint(ccp(0,0))
        layer:setPosition(-99999,0)
        self.bagBg:addChild(layer)
        self.tvLayerTb[k] = layer
        self:initLayer(layer,k)
    else
        self:initLayer(nil,k)
    end
end

function mechaCpuDialog:bagTabClick(tabIdx)
    -- 如果还没选择核心，则不发点击芯片页签
    if tabIdx ~= 5 and mechaVoApi:getCpuIdByPlanId(self.planId) == nil then
        G_showTipsDialog(getlocal("mecha_cpu_prompt1"))
        do return end
    end
    for k,v in pairs(self.smallTabTb) do
        if v:getTag()==(tabIdx+10) then
            v:setEnabled(false)
            self.tabIdx=tabIdx
            -- v.fontLb:setColor(G_ColorWhite)
        else
            v:setEnabled(true)
            -- v.fontLb:setColor(G_ColorGray2)
        end
    end
    self:initHandler(tabIdx)
    for k,v in pairs(self.tvLayerTb) do
        if k==tabIdx then
            v:setPositionX(0)
            v:setVisible(true)
        else
            v:setPositionX(-99999)
            v:setVisible(false)
        end
    end
end

function mechaCpuDialog:getCardData(tabIdx)
    if self.tabDataList[tabIdx] == nil then
        if tabIdx == 5 then -- 核心
            self.tabDataList[tabIdx] = mechaVoApi:getCfg("coreList")
        else -- 芯片
            self.tabDataList[tabIdx] = mechaVoApi:getPlanCanEquipCardsWithFilter(self.planId,tabIdx,self.attIndexList,self.filterColorList)
        end
    end
    return self.tabDataList[tabIdx]
end

function mechaCpuDialog:initLayer(layer,tabIdx)
    if self.tabTvTb[tabIdx] == nil then
        
        local bgWidth = layer:getContentSize().width
        local bgHeight = layer:getContentSize().height
        local cellHeight = 110
        self.tabTvNumTb[tabIdx] = math.ceil(SizeOfTable(self:getCardData(tabIdx))/self.oneRowNum)
        local posXTb = G_getIconSequencePosx(2,bgWidth/self.oneRowNum,bgWidth/2,self.oneRowNum)
        -- 显示部队列表
        local function showTvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                return self.tabTvNumTb[tabIdx]
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(bgWidth, cellHeight)
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                
                local function checkTvScroll()
                    if G_isNull(self.contentBg) == false and self.tabTvTb[tabIdx]:getScrollEnable()==true and self.tabTvTb[tabIdx]:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end

                local function operateCallBack(targetPos)
                    self.operateFlag = true
                    self:refreshCpu(targetPos)
                    self:refreshBagTv()
                end
                local function clickHandler(p1,p2,tag)
                    if checkTvScroll() then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local cellData = self:getCardData(tabIdx)[tag]
                        if cellData then
                            if cellData.core then                
                                mechaVoApi:showCpuCoreSD(self.layerNum+1,self,self.planId,cellData.core,operateCallBack)
                            elseif cellData.id then
                                mechaVoApi:showCpuCardSD(self.layerNum+1,self,cellData.id,operateCallBack,self.planId,nil,self.tabIdx)
                            end
                        end
                    end
                end

                for k = 1, self.oneRowNum, 1 do 
                    local cellIdx = idx * self.oneRowNum + k
                    local cellData = self:getCardData(tabIdx)[cellIdx]
                    if cellData then
                        local iconSp = tabIdx == 5 and mechaVoApi:getCpuSp(cellData.core, clickHandler) or mechaVoApi:getCardSp(cellData.id, nil, nil, nil, clickHandler)
                        iconSp:setPosition(posXTb[k], cellHeight/2)
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        iconSp:setTag(cellIdx)
                        cell:addChild(iconSp,3)
                        
                        local cellBgSp = G_addSp(cell, ccp(posXTb[k], cellHeight/2), "mecha_cardCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                        if tabIdx == 5 then
                            iconSp:setScale(80/G_getH(iconSp))
                            local bgSp = G_addSp(cell, ccp(posXTb[k], cellHeight/2), "mecha_cpuIconBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
                            -- 显示此核心拥有的芯片数量
                            G_addLb(cell, ccp(G_getPx(cellBgSp)+G_getW(cellBgSp)/2-2,G_getPy(cellBgSp)-G_getH(cellBgSp)/2+2), mechaVoApi:getCardNumByCpu(cellData.core), 18, {childNum=4,anchorCcp=ccp(1,0)})
                        else
                            iconSp:setScale(90/G_getH(iconSp))
                            if cellData.id and cellData:getLock() == 1 then
                                -- 显示锁定图标
                                G_addSp(cell, ccp(G_getPx(cellBgSp)+G_getW(cellBgSp)/2-2,G_getPy(cellBgSp)-G_getH(cellBgSp)/2+2), "mecha_cardLock.png", {noTouch=true, anchorCcp=ccp(1,0), childNum=4})
                            end
                        end

                        if cellData.id and cellData:getPlan() then
                            local planIdBgSp = G_addSp(cell, ccp(G_getPx(cellBgSp)+G_getW(cellBgSp)/2-2,G_getPy(cellBgSp)+G_getH(cellBgSp)/2-2), "mecha_card_planBg.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=4})
                            G_addLb(planIdBgSp, ccp(G_getW(planIdBgSp)-2,G_getH(planIdBgSp)-2), cellData:getPlan(), 18, {anchorCcp=ccp(1,1)})
                        end
                    end
                end
                
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd1 = LuaEventHandler:createHandler(showTvCallBack)
        self.tabTvTb[tabIdx] = LuaCCTableView:createWithEventHandler(hd1, CCSizeMake(bgWidth, bgHeight-90), nil)
        self.tabTvTb[tabIdx]:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.tabTvTb[tabIdx]:setAnchorPoint(ccp(0, 0))
        self.tabTvTb[tabIdx]:setPosition(ccp(0,90))
        self.tabTvTb[tabIdx]:setMaxDisToBottomOrTop(50)
        layer:addChild(self.tabTvTb[tabIdx])

        self.noDataLb[tabIdx] = G_addWrapLb(layer, ccp(bgWidth/2,bgHeight/2+55), getlocal("mecha_cpu_prompt7"), G_t4, 400, {fColor=G_ColorWhite,anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
        self.noDataLb[tabIdx]:setVisible(self.tabTvNumTb[tabIdx] < 1)
    else
        if self.tabTvNumTb[tabIdx] == nil then
            self:refreshBagTv(tabIdx)
        end
    end
end

function mechaCpuDialog:refreshBagTv(idx,recordPos)

    if self:checkCanRefresh() == false or G_isNull(self.contentBg) == true then
        do return end
    end

    if self.pauseRefresh == true then
        do return end
    end

    local tabIdx = idx or self.tabIdx
    self.pauseRefresh = true
    self.tabDataList[tabIdx] = nil -- 需要刷新此页的数据
    self.tabTvNumTb[tabIdx] = math.ceil(SizeOfTable(self:getCardData(tabIdx))/self.oneRowNum)

    if self.tabTvTb[tabIdx] then
        local recordPoint = self.tabTvTb[tabIdx]:getRecordPoint()
        self.tabTvTb[tabIdx]:reloadData()
        if recordPos == true then
            self.tabTvTb[tabIdx]:recoverToRecordPoint(recordPoint)
        end
    end

    if G_isNull(self.noDataLb[tabIdx]) == false then
        self.noDataLb[tabIdx]:setVisible(self.tabTvNumTb[tabIdx]<1)
    end

    self.pauseRefresh = false
end

function mechaCpuDialog:refreshPlan()
    if self:checkCanRefresh() == false then
        do return end
    end
    G_showLoginLoading(10,true)
    if G_isNull(self.planNameLb) == false then
        self.planNameLb:setString(getlocal("mecha_plan_name",{self.planId}))
    end
    if G_isNull(self.mechaNameLb) == false then
        if mechaVoApi:getPlanEquipMecha(self.planId) then
            self.mechaNameLb:setString(getlocal("mecha_plan_equip",{mechaVoApi:getMechaNameStr(mechaVoApi:getPlanEquipMecha(self.planId))}))
        else
            self.mechaNameLb:setString("")
        end
    end
    self:refreshCpu()
    -- 切换方案，需要刷新所有页签的数据
    self:resetData()
    self:refreshBagTv(5)
    self:bagTabClick(5)
    G_cancleLoginLoading()
end

function mechaCpuDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function mechaCpuDialog:resetData()
    self.tabDataList = {}
    self.tabTvNumTb = {}
end

function mechaCpuDialog:initTableView()
    
end



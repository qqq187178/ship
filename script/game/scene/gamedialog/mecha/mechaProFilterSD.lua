-- 机甲芯片改造 程式图鉴筛选条件选择
mechaProFilterSD=newSmallDialog:new()

function mechaProFilterSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.maxNum = 3

    -- G_ap("public/mecha/mechaImage_plan")
    return nc
end

function mechaProFilterSD:dispose()
    -- G_rp("public/mecha/mechaImage_plan")
end

function mechaProFilterSD:initOtherParams(params)
    if params.filterType then
        self.filterType = params.filterType -- 1：位置 2：品质 3：位置
    end
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
    if params.initSelect then
        self.initSelect = params.initSelect
    end
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end
end

function mechaProFilterSD:refreshAttSelectIndex()
    if self:checkCanRefresh() == false then
        do return end
    end
    -- 先将旧选择都重置
    for k,v in pairs(self.indexTbOld) do
        local sp = self.indexSpTb[v]
        local checkSp = tolua.cast(sp:getChildByTag(101), "CCSprite")
        if checkSp then
            checkSp:setVisible(false)
        end
    end
    for k,v in pairs(self.indexTb) do
        local sp = self.indexSpTb[v]
        local checkSp = tolua.cast(sp:getChildByTag(101), "CCSprite")
        if checkSp and k < 4 then
            checkSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("newUI_checkFlag_num"..k..".png"))
            checkSp:setVisible(true)
        end
    end 
end

function mechaProFilterSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)

    self.contentBg = CCLayer:create()
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg)

    self.indexSpTb = {}
    self.indexTbOld = {}
    self.indexTb = {}
    self.colorTb = {}
    local posY = self.dialogHeight - 60

    local qualityIdxTb = {3, 4}
    if self.filterType == 1 then

        local cellHeight = 60
        local tvHeight = posY -  90
        local dataList = mechaVoApi:getFleetAttListCfg()
        local rowNum = 2
        local cellNum = math.ceil(SizeOfTable(dataList) / rowNum)
        -- 显示部队列表
        local function showTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(self.dialogWidth, cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local function checkTvScroll()
                    if G_isNull(self.contentBg) == false and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end

                local function clickAttHandler(p1,p2,tag)
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if checkTvScroll() == false then
                        do return end
                    end
                    local cellIdx = tag - 10
                    self.indexTbOld = G_clone(self.indexTb)
                    local existIdx = nil
                    for k,v in pairs(self.indexTb) do
                        if v == cellIdx then
                            existIdx = k
                        end
                    end
                    if existIdx == nil then
                        if #self.indexTb >= self.maxNum then
                            table.remove(self.indexTb, 1) -- 满了，把第一个移除掉
                        end
                        table.insert(self.indexTb, cellIdx) -- 在末尾添加一个新的
                        self:refreshAttSelectIndex() -- 重新排序
                    else
                        table.remove(self.indexTb, existIdx) -- 取消选择
                        self:refreshAttSelectIndex() -- 重新排序
                    end
                end

                for i=1,rowNum,1 do
                    local cellIdx = idx*rowNum + i
                    local v = dataList[cellIdx]
                    local checkBgSp = G_addSp(cell, ccp(30+(i-1)*self.dialogWidth/2, cellHeight/2), "newUI_checkBg_1.png", {tag=10+cellIdx,callFun=clickAttHandler,anchorCcp=ccp(0, 0.5),childNum=3,layerNum=self.layerNum,touchNum=3})
                    self.indexSpTb[cellIdx] = checkBgSp
                    
                    local tmpIdx = self.initSelect[tostring(cellIdx)]
                    if tmpIdx then
                        self.indexTb[tmpIdx] = cellIdx
                    end
                    local checkSp = G_addSp(checkBgSp, ccp(G_getW(checkBgSp)/2, G_getH(checkBgSp)/2), "newUI_checkFlag_num"..(tmpIdx or 1)..".png", {tag=101, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
                    checkSp:setVisible(tmpIdx ~= nil)
                    G_addWrapLb(cell, ccp(G_getPx(checkBgSp)+G_getW(checkBgSp)+10,cellHeight/2), v[3], G_getLS(20,16), 150, {fColor=G_ColorWhite,anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
                
                    G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellHeight/2), "mecha_cardFilterCell.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-15, cellHeight-8), {anchorCcp=ccp(0.5,0.5), childNum=1})
                end
                
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end

        local hd=LuaEventHandler:createHandler(showTvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvHeight),nil)
        self.tv:setPosition(0,90)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setMaxDisToBottomOrTop(50)
        self.contentBg:addChild(self.tv)

        self.addTableViewForbidSp = true -- 增加屏蔽层
        self.tvForbidCfg = { {90+tvHeight, 90}, 5}

        self:refreshAttSelectIndex()
    else

        posY = posY - 15

        local checkSpTb = {}
        local function clickColorHandler(p1,p2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local i = tag-10
            local sp = checkSpTb[i]
            if G_isNull(sp) == false then
                local key = "p"..i 
                if self.filterType == 2 then
                    local quality = qualityIdxTb[i]
                    key = "q"..quality
                end

                sp:setVisible(not sp:isVisible())
                self.colorTb[key] = sp:isVisible() == true and 1 or nil
            end
        end

        local maxIndex = 4
        if self.filterType == 2 then
            maxIndex = #qualityIdxTb
        end
        for i=1,maxIndex,1 do
            local checkBgSp = G_addSp(self.contentBg, ccp(90, posY), "newUI_checkBg_1.png", {tag=10+i,callFun=clickColorHandler,anchorCcp=ccp(0, 1),childNum=3,layerNum=self.layerNum,touchNum=6})
            local checkSp = G_addSp(checkBgSp, ccp(G_getW(checkBgSp)/2+1, G_getH(checkBgSp)/2), "newUI_checkFlag_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
            
            local key = "p"..i 
            local descStr = getlocal("mechaCR_lb_pos", {i})
            local lbColor = G_ColorWhite
            if self.filterType == 2 then
                local quality = qualityIdxTb[i]
                key = "q"..quality
                descStr = getlocal("plane_skill_level_s"..(quality+1))
                lbColor = G_AccessoryColorTb[quality]
            end
            self.colorTb[key] = self.initSelect[key]
            checkSp:setVisible(self.colorTb[key] == 1 or false)
            checkSpTb[i] = checkSp

            G_addWrapLb(self.contentBg, ccp(G_getPx(checkBgSp)+G_getW(checkBgSp)+40,G_getPy(checkBgSp)-G_getH(checkBgSp)/2), descStr, G_t4, 280, {fColor=lbColor,anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
            G_addScale9Sp(self.contentBg, ccp(self.conW/2+2,G_getPy(checkBgSp)-G_getH(checkBgSp)/2), "mecha_cardFilterCell.png", CCRect(9, 9, 2, 2), CCSizeMake(386, 48), {tag=10+i,callFun=clickColorHandler,layerNum=self.layerNum,touchNum=6,anchorCcp=ccp(0.5,0.5), childNum=1})
            posY = G_getPy(checkBgSp) - G_getH(checkBgSp) - 20
        end
    end

    local function clickOkHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cb = self.operateCallBack
        local params = {}
        if self.filterType==1 then
            for k,v in pairs(self.indexTb) do
                params[tostring(v)] = k
            end
        else
            params = self.colorTb
        end
        self:close()
        if cb then
            cb(params)
        end
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2,45), getlocal("confirm"), "newUI_btn5.png","newUI_btn5.png", clickOkHandler, {touchNum=6,anchorCcp=ccp(0.5,0.5),childNum=1})
end

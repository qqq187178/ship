-- 机甲芯片改造 程式图鉴弹板
mechaProBookSD=newSmallDialog:new()

function mechaProBookSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tvW = 540
    nc.filterPosList = {} -- 当前选择的号位
    nc.filterColorList = {} -- 当前选择的品质筛选

    return nc
end

function mechaProBookSD:dispose()

end

function mechaProBookSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function mechaProBookSD:initContent()
    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2, self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})

    local checkSpTb = {}
    
    self.proList = mechaVoApi:filterPro(self.filterPosList, self.filterColorList)

    local oneRowNum = 5
    local tvY = 20
    local tvH = self.dialogHeight-tvY-110
    local tvWidth = self.dialogWidth
    local cellHeight = 100
    local itemWidth = cellHeight-10
    local midW1 = 10
    local sx=G_getCenterSx(self.tvW, itemWidth, oneRowNum, midW1)

    local cellNum = math.ceil(SizeOfTable(self.proList)/oneRowNum)
    local listTv = nil
    
    -- 程式列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()


            for i = 1, oneRowNum, 1 do
                local index = idx*oneRowNum + i
                local prInfo = self.proList[index]
                if prInfo then
                    local ownNum = prInfo.count
                    local posX = sx + (i-1)*(itemWidth + midW1)
                    local posY = cellHeight-5-itemWidth/2
                    
                    -- 图标
                    local function prClick()
                        PlayEffect(audioCfg.mouseClick)
    
                        local prId = prInfo.prId
                        local temp = {}
                        temp[prId]=1

                        local function destroyCallBack()
                            if G_checkCanRrefreshAfterRequest(self) == true then
                                self.proList = mechaVoApi:filterPro(self.filterPosList, self.filterColorList)
                                cellNum = math.ceil(SizeOfTable(self.proList)/oneRowNum)
                                listTv:reloadData()
                            end
                        end
                        mechaVoApi:showProTransSD(self.layerNum+1, prId, destroyCallBack)
                    end
    
                    local itemCfg = {mecha={}}
                    itemCfg.mecha[prInfo.prId] = ownNum
    
                    local itemFormat = FormatItem(itemCfg)[1]
                    local icon,iconScale = G_getItemIcon(itemFormat,itemWidth,false,self.layerNum,prClick)
                    icon:setTouchPriority(-(self.layerNum-1)*20-5)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(posX, posY)
                    cell:addChild(icon, 1)
    
                    -- 拥有数量
                    local numLabel = GetTTFLabel("x"..FormatNumber(ownNum),20/iconScale)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(G_getW(icon)-5, 5)
                    icon:addChild(numLabel, 1)
    
                    if ownNum <= 0 then
                        local maskBg = G_addScale9Sp(cell, ccp(posX, posY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(itemWidth, itemWidth), {anchorCcp=ccp(0.5, 0.5), opacity=180, childNum=3})
                        if ownNum <= 0 then
                            numLabel:setColor(G_ColorRed)
                        end                  
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth, tvH),nil)
    listTv:setPosition(0, tvY)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    listTv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(listTv,3)

    local function onClickFilter(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function refreshCardTv()
            if self:checkCanRefresh()==false then
                do return end
            end
            self.proList = mechaVoApi:filterPro(self.filterPosList, self.filterColorList)
            cellNum = math.ceil(SizeOfTable(self.proList)/oneRowNum)
            listTv:reloadData()
        end

        if tag == 101 then -- 位置
            local function operateCallBack(attIndexTb)
                self.filterPosList = attIndexTb
                refreshCardTv()
            end
            -- 按位置筛选
            mechaVoApi:showProFilterSD(self.layerNum+1, operateCallBack, 3, self.filterPosList)
        elseif tag == 102 then -- 品质
            local function operateCallBack(colorTb)
                self.filterColorList = colorTb
                refreshCardTv()
            end
            -- 按品质筛选
            mechaVoApi:showProFilterSD(self.layerNum+1, operateCallBack, 2, self.filterColorList)
        end
    end

    local btnY = self.dialogHeight-77
    -- 位置
    local sortPosItem = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-18, btnY), "", "newUI_filter_color.png","newUI_filter_color.png", onClickFilter, {anchorCcp=ccp(1, 0.5),touchNum=8,tag=101})

    -- 品质
    local sortColorItem = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-75, btnY), "", "newUI_filter_number.png","newUI_filter_number.png", onClickFilter, {anchorCcp=ccp(1, 0.5),touchNum=8,tag=102})

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end









acNsxShowReward = smallDialog:new()

function acNsxShowReward:new(x,y)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = x
    nc.dialogHeight = y
    
    return nc
end

function acNsxShowReward:init(layerNum, parent, closeCallBack)
    local vo=acNsxVoApi:getAcVo()
    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function closeHandler()
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        closeHandler()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1, 1))
    closeBtnItem:setPosition(ccp(self.dialogWidth - 2, self.dialogHeight + 5))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 6)
    self.closeBtn:setPosition(0, 0)
    dialogBg:addChild(self.closeBtn)

    local titleStr = getlocal("ac_nsx_lb3")
    if vo.appear and vo.appear > 1 then
        titleStr = getlocal("ac_nsx_c"..vo.appear.."_lb3")
    end
    
    local titleLb = GetTTFLabel(titleStr, G_getLS(22, 18))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183, 247, 255))
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local selectBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth - 4, self.dialogHeight - 125))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5, 1))
    selectBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 105))
    dialogBg:addChild(selectBg)
    
    local tabLayerNum = 2--标签数量
    local stoneTabIdx = 1--当前标签
    
    local tvLayerTb = {}
    -- 一行显示5个宝石
    local oneRowNum = 3
    local tvWidth = selectBg:getContentSize().width - 10
    local tvHeight = (selectBg:getContentSize().height - 80) / 2
    local cellHeight = 120*0.9
    local iconSclae = 1
    -- tabLayerNum个layer
    for tabIdx = 1, tabLayerNum do
        
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(selectBg:getContentSize().width, selectBg:getContentSize().height - 50))
        layer:setAnchorPoint(ccp(0, 0))
        layer:setPosition(-9999, 0)
        layer:setVisible(false)
        selectBg:addChild(layer)
        tvLayerTb[tabIdx] = layer
        
        if tabIdx == stoneTabIdx then
            layer:setPositionX(0)
            layer:setVisible(true)
        end
        
        local rewardTb = armyUniformVoApi:getUniformForBook(5 - tabIdx)
        local showStoneNum = SizeOfTable(rewardTb)
        local iconWidth = (tvWidth - 20) / oneRowNum
        local iconPosXTb = G_getIconSequencePosx(1, iconWidth, iconWidth / 2 + 10, oneRowNum)
         -- 所有宝石的tableview
        local allStoneTv = nil
        -- 显示宝石
        local function showStoneTvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                if tabIdx == 1 then
                    local tvLen=0
                    for k, v in pairs(vo.acCfg.drawRewardList)do
                        if v.isShow == 1 then
                            tvLen = tvLen + 1
                        end
                    end
                    return tvLen
                else
                    return math.ceil(#FormatItem(vo.acCfg.pool)/3)
                end
            elseif fn == "tableCellSizeForIndex" then
                --for k, v in pairs(vo.acCfg.drawRewardList) do
                    --if v.index == idx+1 then
                        --if v.buffId ~= nil then
                            --cellHeight = cellHeight*3/4
                        --end
                    --end
                --end
                --cellHeight=cellHeight+1
                return CCSizeMake(tvWidth, cellHeight)
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                
                if tabIdx == 1 then
                    --积分展示标签页
                    local itemW = cellHeight/3
                    local itemX = 0
                    local itemY = cellHeight*2/3
                    local nsxItemCount=0
                    local nsxStampTb = FormatItem(vo.acCfg.drawShowProp)
                    for k, v in pairs(vo.acCfg.drawRewardList)do
                        if v.index == idx + 1 and v.isShow == 1 then
                            --有buff
                            if v.buffId ~= nil then
                                local buffLb=G_addLb(cell, ccp(20,10), G_getHxBuffName(v.buffId), G_getLS(20,16), {anchorCcp=ccp(0,0)})
                                buffLb:setColor(G_orangeBtnColor)

                                --三枚图章
                                for i = 1, #k, 1 do
                                    for j = 1, string.sub(k,i,i), 1 do
                                        G_addItem(cell, self.layerNum, ccp(itemX + nsxItemCount * (itemW+20),itemY-20), itemW+20, nsxStampTb[i], {anchorCcp=ccp(0,0), touchNum=2, isShowNum=false})
                                        nsxItemCount = nsxItemCount + 1
                                    end
                                    if nsxItemCount == 3 then --每次抽奖总共抽出三枚图章
                                        break
                                    end
                                end
                                --图章组合的名称以及获得多少爱意和甘露，爱意以及甘露的图标
                                local splitSp=G_addSp(cell, ccp(0, 0), "acNsx_showReward_split.png", {anchorCcp=ccp(0,0)})
                                splitSp:setScaleX(G_SW/splitSp:getContentSize().width)
                                G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)-30,itemY-15), itemW, FormatItem(vo.acCfg.rankProp)[1], {anchorCcp=ccp(1,0), touchNum=2, isShowNum=false})
                                G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)-30-itemW-10,itemY-15), itemW, FormatItem(vo.acCfg.shopProp)[1], {anchorCcp=ccp(1,0), touchNum=2, isShowNum=false})
                                
                                local lbStr = getlocal("ac_nsx_lb"..idx+4)
                                if vo.appear and vo.appear > 1 then
                                    lbStr = getlocal("ac_nsx_c"..vo.appear.."_lb"..idx+4)
                                end
                                G_addLb(cell, ccp(20,cellHeight/3), lbStr, G_getLS(20,16), {anchorCcp=ccp(0,0)})
                                G_addLb(cell, ccp(G_getW(self.bgLayer)-30,cellHeight/3-10), getlocal("ac_zglb_lb9",{v.rankPropNums}), G_getLS(20,16), {anchorCcp=ccp(1,0)})

                                break
                            else
                                --三枚图章
                                for i = 1, #k, 1 do
                                    for j = 1, string.sub(k,i,i), 1 do
                                        G_addItem(cell, self.layerNum, ccp(itemX + nsxItemCount * (itemW+30),itemY-30), itemW+30, nsxStampTb[i], {anchorCcp=ccp(0,0), touchNum=2, isShowNum=false})
                                        nsxItemCount = nsxItemCount + 1
                                    end
                                    if nsxItemCount == 3 then --每次抽奖总共抽出三枚图章
                                        break
                                    end
                                end
                                --图章组合的名称以及获得多少爱意和甘露，爱意以及甘露的图标
                                local splitSp=G_addSp(cell, ccp(0, 0), "acNsx_showReward_split.png", {anchorCcp=ccp(0,0)})
                                splitSp:setScaleX(G_SW/splitSp:getContentSize().width)
                                G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)-30,itemY-15), itemW, FormatItem(vo.acCfg.rankProp)[1], {anchorCcp=ccp(1,0), touchNum=2, isShowNum=false})
                                G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)-30-itemW-10,itemY-15), itemW, FormatItem(vo.acCfg.shopProp)[1], {anchorCcp=ccp(1,0), touchNum=2, isShowNum=false})

                                local lbStr = getlocal("ac_nsx_lb"..idx+4)
                                if vo.appear and vo.appear > 1 then
                                    lbStr = getlocal("ac_nsx_c"..vo.appear.."_lb"..idx+4)
                                end
                                G_addLb(cell, ccp(20,25), lbStr, G_getLS(20,16), {anchorCcp=ccp(0,0)})
                                G_addLb(cell, ccp(G_getW(self.bgLayer)-30,cellHeight/3-10), getlocal("ac_zglb_lb9",{v.rankPropNums}), G_getLS(20,16), {anchorCcp=ccp(1,0)})
                                break
                            end
                        end
                    end

                else
                    --道具展示标签页
                    local itemW = cellHeight*5/6
                    local nsxRewardTb = FormatItem(vo.acCfg.pool,nil,true)
                    local nsxShowFdj = {nil,nil,nil}
                    local nsxItem={}

                    if nsxRewardTb[idx*3+1] then
                        nsxItem[1]=G_addItem(cell, self.layerNum, ccp(80,cellHeight/2), itemW, nsxRewardTb[idx*3+1], {anchorCcp=ccp(0,0.5), touchNum=3, isShowNum=true})
                    end

                    if nsxRewardTb[idx*3+2] then
                        nsxItem[2]=G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)/2,cellHeight/2), itemW, nsxRewardTb[idx*3+2], {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=true})
                    end

                    if nsxRewardTb[idx*3+3] then
                        nsxItem[3]=G_addItem(cell, self.layerNum, ccp(G_getW(self.bgLayer)-80,cellHeight/2), itemW, nsxRewardTb[idx*3+3], {anchorCcp=ccp(1,0.5), touchNum=3, isShowNum=true})
                    end

                    for i = 1, 3, 1 do
                        if nsxRewardTb[idx*3+i] and nsxRewardTb[idx*3+i].type=="p" then
                            G_showPropDetail2(nsxRewardTb[idx*3+i].key,nsxItem[i],nil,nil,self.layerNum+1,nil,0)--宝箱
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
        local hd1 = LuaEventHandler:createHandler(showStoneTvCallBack)
        allStoneTv = LuaCCTableView:createWithEventHandler(hd1, CCSizeMake(tvWidth, selectBg:getContentSize().height - 14), nil)
        allStoneTv:setTableViewTouchPriority(-(layerNum - 1) * 20 - 4)
        allStoneTv:setAnchorPoint(ccp(0, 0))
        allStoneTv:setPosition(ccp(5, 7))
        allStoneTv:setMaxDisToBottomOrTop(80)
        layer:addChild(allStoneTv, 2)
    end
    
    local stoneTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag - 10
        for k, v in pairs(stoneTabTb) do
            if v:getTag() == (tabIdx + 10) then
                v:setEnabled(false)
                stoneTabIdx = tabIdx
                local lb = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                if lb then
                    lb:setColor(G_textColor)
                end
            else
                v:setEnabled(true)
                local lb = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                if lb then
                    lb:setColor(G_subTabTitleColorUnselected)
                end
            end
        end
        for k, v in pairs(tvLayerTb) do
            if k == tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end
    
    local tabMenu = CCMenu:create()
    local posXTb = G_getIconSequencePosx(2, (self.dialogWidth - 10) / 4, self.dialogWidth / 2, 4)
    for k = 1, tabLayerNum do
        local tabStr = getlocal("ac_nsx_lb" .. k)
        if vo.appear and vo.appear > 1 then
            tabStr = getlocal("ac_nsx_c"..vo.appear.."_lb"..k)
        end
        local tabItem = GetButtonItem8("adj_tab_3.png", onClickTab, tabStr, G_getLS(20, 16), 31)
        tabItem:setAnchorPoint(ccp(0.5, 0))
        tabItem:setPosition(posXTb[k], self.dialogHeight - 104)
        tabMenu:addChild(tabItem)
        tabItem:setTag(k + 10)
        tabItem:setEnabled(true)
        
        stoneTabTb[k] = tabItem
    end
    tabMenu:setPosition(ccp(0, 0))
    tabMenu:setTouchPriority(-(layerNum - 1) * 20 - 6)
    dialogBg:addChild(tabMenu, 1)
    
    onClickTab(stoneTabIdx + 10)
    
    local forbidSpTop = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    forbidSpTop:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    forbidSpTop:setOpacity(0)
    forbidSpTop:setAnchorPoint(ccp(0.5, 0))
    forbidSpTop:setPosition(G_VisibleSizeWidth / 2, selectBg:getPositionY())
    forbidSpTop:setTouchPriority(-(layerNum - 1) * 20 - 5)
    dialogBg:addChild(forbidSpTop, 1)
    
    local forbidSpBottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    forbidSpBottom:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    forbidSpBottom:setOpacity(0)
    forbidSpBottom:setAnchorPoint(ccp(0.5, 1))
    forbidSpBottom:setPosition(G_VisibleSizeWidth / 2, selectBg:getPositionY() - selectBg:getContentSize().height)
    forbidSpBottom:setTouchPriority(-(layerNum - 1) * 20 - 5)
    dialogBg:addChild(forbidSpBottom, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    --G_addBtn(dialogBg,layerNum+1, ccp(G_getW(dialogBg)/2,30), getlocal("activity_huoxianmingjiang_queren"), "ac_common_btn13.png", "ac_common_btn14.png", close, {anchorCcp=ccp(0.5,0), touchNum=1}) 

end

function acNsxShowReward:dispose()
    
    self.bgLayer = nil
    self = nil
end


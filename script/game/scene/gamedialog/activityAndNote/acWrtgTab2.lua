-- 万人团购tab2 积分兑换奖励页签
acWrtgTab2=commonDialog:new()

function acWrtgTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acWrtgTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acWrtgTab2:initTableView()
    local vo=acWrtgVoApi:getAcVo()

    local contentPosY = self.parent.contentPosY

    -- 一行描述
    local curScore = acWrtgVoApi:getCurScore() -- 当前积分
    self.curScoreLb = G_addWrapLb(self.bgLayer, ccp(20, self.parent.contentPosY - 10), getlocal("ac_wrtg_lb2", {curScore}), G_getLS(20,16), G_SW - 40, {anchorCcp=ccp(0, 1), lbType="left", childNum=2, fColor=G_subTitleColor})
    local descLb1 = G_addWrapLb(self.bgLayer, ccp(self.curScoreLb:getPositionX(), self.curScoreLb:getPositionY() - G_getH(self.curScoreLb) - 5), getlocal("ac_wrtg_lb1", {vo.acCfg.GemScore[1], vo.acCfg.GemScore[2]}), G_getLS(20,16), G_SW - 40, {anchorCcp=ccp(0, 1), lbType="left", childNum=2, fColor=G_subTitleColor})

    self.tvH = contentPosY - 10 - G_getH(descLb1) - G_getH(self.curScoreLb) - 20

    local rewardBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    rewardBkg:setTouchPriority(-(self.layerNum-1)*20-1)
    rewardBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, contentPosY - 10))
    rewardBkg:setOpacity(80)
    rewardBkg:setAnchorPoint(ccp(0, 0))
    rewardBkg:setPosition(15, 25)
    self.bgLayer:addChild(rewardBkg, 1)

    -- tv
    local allRewardList = acWrtgVoApi:getAllRewardInfo()
    self.allRewardList = allRewardList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 15))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)

end

function acWrtgTab2:eventHandler(handler,fn,idx,cel)
    local vo=acWrtgVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        return #self.allRewardList
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 150
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight = 150
        local vo=acWrtgVoApi:getAcVo()
        local allCfg=self.allRewardList[idx + 1]
        local cfg=allCfg.cfg

        -- 奖励内容的背景
        local backSprie
        local bkgstr = "ac_jtczyl_cell.png"
        if vo and vo.version == 2 then
            bkgstr = "ac_wrtg_CellBkg2.png"
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bkgstr, CCRect(14,14,1,1), function()end)
            backSprie:setContentSize(CCSizeMake(G_SW - 40, cellHeight - 10))
            backSprie:setPosition(ccp(20, cellHeight))
            backSprie:setAnchorPoint(ccp(0, 1))
            cell:addChild(backSprie)
        else
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bkgstr, CCRect(300,100,1,1), function()end)
            backSprie:setContentSize(CCSizeMake(G_SW - 40, cellHeight - 10))
            backSprie:setPosition(ccp(20, cellHeight))
            backSprie:setAnchorPoint(ccp(0, 1))
            cell:addChild(backSprie)
        end
        if vo and vo.version == 2 then
            G_addSp(backSprie, ccp(0,130), "ac_wrtg_CellBkg.png", {anchorCcp=ccp(0,0.5)})
        end

        local bkgW=backSprie:getContentSize().width
        local bkgH=backSprie:getContentSize().height
        
        local needScore = cfg.score
        local ownScore = acWrtgVoApi:getCurScore()
        local curScore = math.min(needScore, ownScore) -- 当前积分

        local rewardDesc= getlocal("ac_wrtg_lb7", {curScore, needScore})
        local rewardDescLb = GetTTFLabelWrap(rewardDesc, G_getLS(22,18), CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        rewardDescLb:setPosition(10, bkgH-5)
        if vo and vo.version == 2 then
            rewardDescLb:setPosition(10, bkgH)
            rewardDescLb:setFontSize(G_getLS(20,18))
        end
        rewardDescLb:setAnchorPoint(ccp(0, 1))
        
        backSprie:addChild(rewardDescLb, 2)
    
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        local award = FormatItem(cfg.r, true, true)
        for j = 1, #award do
            local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0))
            icon:setPosition(ccp(15 + (j - 1) * 90, 15))
            backSprie:addChild(icon)

            if award[j].type=="p" then
                G_showPropDetail2(award[j].key,icon,nil,nil,self.layerNum,nil,0)
            end
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)
        end
    
        local rewardStatus = acWrtgVoApi:getScoreRewardState(allCfg.originIndex) -- 0 前往第一个页签 1 能换但是没换的 2 换完的
        local btnStr = getlocal("activity_heartOfIron_goto")
        if rewardStatus == 1 then -- 积分够且没兑换
            btnStr = getlocal("daily_scene_get")
        elseif rewardStatus == 2 then --已兑换
            btnStr = getlocal("ac_wrtg_lb6")
        end
    
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)
            if rewardStatus == 0 then -- 前往
                if self.parent and self.parent.tabClick then
                    self.parent:tabClick(0)
                end
            elseif rewardStatus == 1 then -- 兑换
                local function refreshFunc()
                    self.allRewardList = acWrtgVoApi:getAllRewardInfo()
                    self:updateUI()
                end
                acWrtgVoApi:rechargeReward(allCfg.originIndex, refreshFunc)
            end
        end
        local btnPosX = 510
        local btnPosY = 45
        local btnItem
        local btnPic1,btnDownPic1 = "ac_common_btn15.png", "ac_common_btn16.png"
        local btnPic2,btnDownPic2 = "ac_common_btn17.png","ac_common_btn18.png"
        if vo and vo.version > 1 then
            btnPic1,btnDownPic1 = "ac_wrtg_btn_bn.png", "ac_wrtg_btn_bn.png"
            btnPic2,btnDownPic2 = "ac_wrtg_btn_ln.png","ac_wrtg_btn_ln.png"
        end

        if rewardStatus == 0 then
            btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
        else
            btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
        end
        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(btnPosX, btnPosY))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
        backSprie:addChild(btnMenu)
        
        local btnLabel = GetTTFLabel(btnStr, G_getLS(20, 16))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(btnPosX, btnPosY)
        backSprie:addChild(btnLabel, 1)

        if rewardStatus == 2 then
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acWrtgTab2:updateUI()
    local acVo = acWrtgVoApi:getAcVo()
    if acVo ~= nil then
        -- if self.parent.curScoreLb then -- 刷新积分值标签
        --     local curScore = acVo.tscore
        --     self.parent.curScoreLb:setString(getlocal("ac_wrtg_lb2", {curScore}))
        -- end
        if self.curScoreLb then -- 刷新积分值标签
            local curScore = acWrtgVoApi:getCurScore() -- 当前积分
            self.curScoreLb:setString(getlocal("ac_wrtg_lb2", {curScore}))
        end
        if self and self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acWrtgTab2:dispose()
    self.allRewardList = nil
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end


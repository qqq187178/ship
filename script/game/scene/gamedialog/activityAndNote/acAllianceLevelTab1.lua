acAllianceLevelTab1={
    rewardBtnState = nil,
}

 function acAllianceLevelTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil;
    self.bgLayer=nil;
    
    self.layerNum=nil;

    self.rewardMenu = nil

    return nc;

end

function acAllianceLevelTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initTableView()
    
    self:updateRewardBtn()

    return self.bgLayer
end

-- 更新领奖按钮显示
function acAllianceLevelTab1:updateRewardBtn()
    local fontSize = G_getLS(20, 18)
    local state = 1
    if acAllianceLevelVoApi:hadReward() == true then -- 已经领过了
        state = 3
    elseif acAllianceLevelVoApi:canReward() == true then -- 可领取
        state = 2
    else
        state = 1
    end
    if self.rewardBtnState ~= state then
        if self.rewardMenu ~= nil then
            self.bgLayer:removeChild(self.rewardMenu,true)
            self.rewardMenu = nil
        end
        self.rewardBtnState = state
        local function hadReward(tag,object)
        end

        local function getReward(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            --领取奖励
            self:getReward()
        end
        local rewardBtn
        if state == 3 then
            rewardBtn =GetButtonItem("ac_common_btn15.png","ac_common_btn16.png","ac_common_btn16.png",hadReward,3,getlocal("activity_hadReward"),fontSize)
            rewardBtn:setEnabled(false)
        else
            rewardBtn =GetButtonItem("ac_common_btn17.png","ac_common_btn18.png","ac_common_btn18.png",getReward,3,getlocal("newGiftsReward"),fontSize)
            if state == 2 then
                rewardBtn:setEnabled(true)
            elseif state == 1 then
                rewardBtn:setEnabled(false)
            end
        end
        rewardBtn:setAnchorPoint(ccp(0.5, 0.5))
        rewardBtn:setScale(1.2)
        self.rewardMenu=CCMenu:createWithItem(rewardBtn)
        self.rewardMenu:setPosition(ccp(G_VisibleSizeWidth/2, self.bottomHeght/2))
        self.rewardMenu:setTouchPriority(-(self.layerNum-1)*20-8)
        self.bgLayer:addChild(self.rewardMenu) 
    end

end

function acAllianceLevelTab1:initTableView()
    self.bottomHeght = 80
    self.topHeight = 370
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-self.topHeight-self.bottomHeght - 10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,self.bottomHeght))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acAllianceLevelTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(G_SW, 160 * SizeOfTable(acAllianceLevelVoApi:getAcCfg()))
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local fontSize = G_getLS(20, 16)
        local acCfg = acAllianceLevelVoApi:getAcCfg() -- 奖励配置
        local rewardLen = SizeOfTable(acCfg) -- 奖励配置个数
        local singleH = 160 -- 单个奖励cell高度
        local totalH = singleH * rewardLen
        local posYBegin = totalH
        local cfg -- 单个奖励配置
        local rank
        local award
        for i=1,rewardLen do
            cfg = acCfg[i]
            rank = cfg.rank
            award = cfg.award
            
            -- 奖励大背景
            local backSprite
            local beginX = 74
            if SizeOfTable(rank) > 1 then
                backSprite = G_addSp(cell, ccp(G_SW/2, posYBegin), "ac_allianceLevel_cell3.png", {anchorCcp=ccp(0.5, 1), childNum = 1})
                local rankTwoLable = GetTTFLabel(getlocal("rankTwo",{rank[1],rank[2]}), fontSize)
                rankTwoLable:setPosition(ccp(beginX, G_getH(backSprite)/2))
                backSprite:addChild(rankTwoLable)
            else
                if rank[1] ~= nil and tonumber(rank[1]) > 0 and tonumber(rank[1])  < 4 then
                    backSprite = G_addSp(cell, ccp(G_SW/2, posYBegin), "ac_allianceLevel_cell"..rank[1]..".png", {anchorCcp=ccp(0.5, 1), childNum = 1})
                    local rankSp
                    if tonumber(rank[1])==1 then
                        rankSp=CCSprite:createWithSpriteFrameName("top1.png")
                    elseif tonumber(rank[1])==2 then
                        rankSp=CCSprite:createWithSpriteFrameName("top2.png")
                    elseif tonumber(rank[1])==3 then
                        rankSp=CCSprite:createWithSpriteFrameName("top3.png")
                    end
                    rankSp:setPosition(ccp(beginX, G_getH(backSprite)/2))
                    backSprite:addChild(rankSp)
                else
                    backSprite = G_addSp(cell, ccp(G_SW/2, posYBegin), "ac_allianceLevel_cell3.png", {anchorCcp=ccp(0.5, 1), childNum = 1})
                    local rankOneLable = GetTTFLabel(getlocal("rankOne",{rank[1]}), fontSize)
                    rankOneLable:setPosition(ccp(beginX, G_getH(backSprite)/2))
                    backSprite:addChild(rankOneLable)
                end
            end
            -- 团长、团员
            local lbBeginX = 205
            local lbWidth = 125
            local centerY1 = 35
            local centerY2 = 115
            local role2 = G_addWrapLb(backSprite, ccp(lbBeginX, centerY2), getlocal("alliance_role2"), fontSize, lbWidth, {anchorCcp=ccp(0, 0.5), lbType="left", fColor=ccc3(250, 228, 146)})
            local role0 = G_addWrapLb(backSprite, ccp(lbBeginX, centerY1), getlocal("alliance_role0"), fontSize, lbWidth, {anchorCcp=ccp(0, 0.5), lbType="left"})

            -- 奖励展示
            local itemBeginX = lbBeginX + lbWidth + 10
            self:addRewardIcons(FormatItem(award[1],true), backSprite, itemBeginX, centerY2)
            self:addRewardIcons(FormatItem(award[2],true), backSprite, itemBeginX, centerY1)

            posYBegin = posYBegin - singleH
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

function acAllianceLevelTab1:addRewardIcons(award, bg, initX, initY)
    local iconSize = 65
    if award ~= nil then
        for k,v in pairs(award) do
            local icon, iconScale = G_getItemIcon(award[k], iconSize, true, self.layerNum)

            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(initX + (k-1) * (iconSize + 10), initY))
            bg:addChild(icon)
            
            local numLabel = GetTTFLabel("x"..FormatNumber(award[k].num), 20/iconScale)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(icon:getContentSize().width - 10, 5)
            icon:addChild(numLabel, 1)

        end
    end
end

function acAllianceLevelTab1:getReward()
    local function getRewardSuccess(fn,data)
        self:getRewardSuccess(fn,data)
    end
    PlayEffect(audioCfg.mouseClick)
    if acAllianceLevelVoApi:canReward() == true then
        socketHelper:getAllianceLevelReward(acAllianceLevelVoApi:getSelfRank(), getRewardSuccess)
    end
end

function acAllianceLevelTab1:getRewardSuccess(fn,data)
    local ret,sData=base:checkServerData(data)
    if ret==true then        
        -- local reward = acAllianceLevelVoApi:getMyReward()
        if sData.data.reward then
            local reward = sData.data.reward
            local awardTab=FormatItem(reward,true)
            for k,v in pairs(awardTab) do
                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
            end
            G_showRewardTip(awardTab, true)
  
            acAllianceLevelVoApi:afterGetReward()
            self:updateRewardBtn() -- 更新领奖按钮
        end
    elseif sData.ret==-1975 then
        acAllianceLevelVoApi:update()
    end
end

function acAllianceLevelTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.topHeight = nil
    self.bottomHeght = nil
    self.bgLayer=nil
    self.tv=nil
    self.layerNum=nil
    self.rewardMenu =nil
    self.tv=nil
    self.rewardBtnState = nil
    self = nil
end
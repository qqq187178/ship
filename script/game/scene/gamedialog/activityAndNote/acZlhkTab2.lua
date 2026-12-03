--战略回馈页面2
acZlhkTab2={}

function acZlhkTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil
    self.tv = nil
    return nc
end

function acZlhkTab2:init(layerNum,parent)
    local vo=acZlhkVoApi:getAcVo()
    if vo and vo.version then
        self.version = vo.version
    end
    if self.version==7 then
        self.version=1
    elseif self.version==8 then
        self.version=4
    elseif self.version==9 then
        self.version=6
    end
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function acZlhkTab2:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mainBg=CCSprite:create("public/acZlhk/acZlhk_topBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mainBg:setAnchorPoint(ccp(0.5,1))
    mainBg:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 160)
    self.bgLayer:addChild(mainBg)

    local bkgW=mainBg:getContentSize().width
    local bkgH=mainBg:getContentSize().height

    local fontSize = G_getLS(20,18)

    local timeTitleLb = GetTTFLabelWrap(getlocal("activity_timeLabel"),fontSize,CCSizeMake(290,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    timeTitleLb:setAnchorPoint(ccp(0,1))
    timeTitleLb:setPosition(ccp(272,bkgH - 30))
    mainBg:addChild(timeTitleLb)

    local timeLb=GetTTFLabel(acZlhkVoApi:getTimeStr(),fontSize)
    timeLb:setAnchorPoint(ccp(0.5,1))
    timeLb:setPosition(418, timeTitleLb:getPositionY() - timeTitleLb:getContentSize().height-5)
    mainBg:addChild(timeLb)
    timeLb:setColor(G_ColorBlue)

    local timeReLb=GetTTFLabel(acZlhkVoApi:getRewardTimeStr(),fontSize)
    timeReLb:setAnchorPoint(ccp(0.5,0))
    timeReLb:setPosition(418, bkgH - 150)
    mainBg:addChild(timeReLb)
    timeReLb:setColor(G_ColorBlue)

    local timeReTitleLb = GetTTFLabelWrap(getlocal("recRewardTime"),fontSize,CCSizeMake(290,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    timeReTitleLb:setAnchorPoint(ccp(0,0))
    timeReTitleLb:setPosition(ccp(272,timeReLb:getPositionY() + timeReLb:getContentSize().height+5))
    mainBg:addChild(timeReTitleLb)

    local lineSp = CCSprite:createWithSpriteFrameName("acLuckyCard2018_title_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(G_VisibleSizeWidth*0.5,0)
    mainBg:addChild(lineSp)
    
    --奖励预览
    local rewardBgH = 210
    if G_isIphone5()==true or G_isIphoneX() == true then
        rewardBgH = 240
    end
    local rewardBg =LuaCCScale9Sprite:createWithSpriteFrameName("acZlhk_lbBg.png",CCRect(203,20,2,2),function ()end)
    rewardBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,rewardBgH))
    rewardBg:setAnchorPoint(ccp(0.5,0))
    rewardBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 100))
    self.bgLayer:addChild(rewardBg)

    local rewardTitleBg=CCSprite:createWithSpriteFrameName("yellowLight_titleBg.png")
    rewardTitleBg:setAnchorPoint(ccp(0.5,1))
    rewardTitleBg:setPosition(rewardBg:getContentSize().width*0.5,rewardBg:getContentSize().height)
    rewardBg:addChild(rewardTitleBg)

    local rewardLb = GetTTFLabelWrap(getlocal("super_weapon_challenge_reward_preview"),fontSize,CCSizeMake(rewardBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    rewardLb:setAnchorPoint(ccp(0.5,1))
    rewardLb:setPosition(ccp(rewardBg:getContentSize().width*0.5,rewardBg:getContentSize().height-15))
    rewardBg:addChild(rewardLb)

    local giftSp,giftLb
    local giftX,giftY = 0,rewardBg:getContentSize().height - rewardTitleBg:getContentSize().height
    local function clickCallBack(object,fn,tag)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acZlhkRewardDialog"
        local td=acZlhkRewardDialog:new()
        td:init(self.layerNum+1,tag==1 and 2 or 1)
    end
    for i=1,2 do
        if i == 1 then
            giftX = rewardBg:getContentSize().width * 0.75
            giftSp = LuaCCSprite:createWithSpriteFrameName("acZlhk_allianceReward.png",clickCallBack)
        else
            giftX = rewardBg:getContentSize().width * 0.25
            giftSp = LuaCCSprite:createWithSpriteFrameName("acZlhk_personReward.png",clickCallBack)
        end
        giftSp:setAnchorPoint(ccp(0.5,1))
        giftSp:setPosition(ccp(giftX,giftY))
        rewardBg:addChild(giftSp)
        giftSp:setTouchPriority(-(self.layerNum-1)*20-2)
        giftSp:setTag(i)

        giftLb = GetTTFLabelWrap(getlocal("allianceDomain_war_reward_"..i),fontSize,CCSizeMake(rewardBg:getContentSize().width*0.5-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        giftLb:setAnchorPoint(ccp(0.5,1))
        giftLb:setPosition(ccp(giftX,giftY-giftSp:getContentSize().height - 5))
        rewardBg:addChild(giftLb)
    end
    --活动规则
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("acZlhk_lbBg.png",CCRect(203,20,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,mainBg:getPositionY() - mainBg:getContentSize().height - rewardBg:getPositionY()-rewardBg:getContentSize().height - 20))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(G_VisibleSizeWidth*0.5, rewardBg:getPositionY() + rewardBg:getContentSize().height + 5))
    self.bgLayer:addChild(tvBg)

    local ruleTitleBg=CCSprite:createWithSpriteFrameName("yellowLight_titleBg.png")
    ruleTitleBg:setAnchorPoint(ccp(0.5,1))
    ruleTitleBg:setPosition(tvBg:getContentSize().width*0.5,tvBg:getContentSize().height)
    tvBg:addChild(ruleTitleBg)

    local ruleLb = GetTTFLabelWrap(getlocal("activity_ruleLabel"),fontSize,CCSizeMake(rewardBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    ruleLb:setAnchorPoint(ccp(0.5,1))
    ruleLb:setPosition(ccp(tvBg:getContentSize().width*0.5,tvBg:getContentSize().height-15))
    tvBg:addChild(ruleLb)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,ruleLb:getPositionY() - ruleLb:getContentSize().height - 10),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,0))
    tvBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local function viewFun()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acZlhkRankDialog"
        local rankDialog=acZlhkRankDialog:new(self.layerNum+1)
        local tbArr={getlocal("serverWarLocal_against_rank_tab3"),getlocal("serverWarLocal_against_rank_tab2")}
        local dialog
        if self.version ~= nil and self.version == 1 then
            dialog=rankDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("ac_zlhk_rankTitle"),true,self.layerNum+1)
        elseif self.version and self.version > 1 then
            dialog=rankDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("ac_zlhk_rankTitle_v"..self.version),true,self.layerNum+1)
        end
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local viewBtn=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",viewFun,2,getlocal("serverCompetition_reward_to_rank"),G_getLS(20,16))
    local viewMenu=CCMenu:createWithItem(viewBtn)
    viewMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    viewMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,50))
    self.bgLayer:addChild(viewMenu)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acZlhkTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 6
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth-40,self:getCellHeight(idx))
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        self:initCell(cell,idx)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acZlhkTab2:getCellHeight(idx)
    local cellH = 10
    local cellW = 608
    local fontSize = G_getLS(20,18)
    local descStr
    if idx == 4 then
        if self.version ~= nil and self.version == 1 then
            descStr = getlocal("ac_zlhk_rule5",{acZlhkVoApi:getRewardGetLimit()})
        elseif self.version and self.version > 1 then
            descStr = getlocal("ac_zlhk_rule5_v"..self.version,{acZlhkVoApi:getRewardGetLimit()})
        end
    elseif idx == 5 then
        if self.version ~= nil and self.version == 1 then
            descStr = getlocal("ac_zlhk_rule6",{acZlhkVoApi:getAllianceRankLimit(),acZlhkVoApi:getRankNumLimit(2)})
        elseif self.version and self.version > 1 then
            descStr = getlocal("ac_zlhk_rule6_v"..self.version,{acZlhkVoApi:getAllianceRankLimit(),acZlhkVoApi:getRankNumLimit(2)})
        end
    else
        if self.version ~= nil and self.version == 1 then
            descStr = getlocal("ac_zlhk_rule"..(idx+1))
        elseif self.version and self.version > 1 then
            descStr = getlocal("ac_zlhk_rule"..(idx+1).."_v"..self.version)
        end
    end
    local descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(cellW-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    cellH = cellH + descLb:getContentSize().height + 10
    local ruleNum = 4
    if idx == 1 then
        local scoreCfg = acZlhkVoApi:getScoreCfg()
        local cfgTb
        if self.version ~= nil and self.version == 1 then
            cfgTb = {"ax1","ax11","ax12","ax21"}
        elseif self.version and self.version == 2 then
            cfgTb = {"exp","r1","r2",""}
        elseif self.version and self.version == 3 then
            cfgTb = {"b1","b5","",""}
        elseif self.version and self.version == 4 then
            cfgTb = {"elite_p1","elite_p2","elite_p6",""}
        elseif self.version and self.version == 5 then
            cfgTb = {"aitroops_exp","aitroops_p1","aitroops_p2","aitroops_p3","aitroops_p4","aitroops_f11","aitroops_f12","aitroops_f13","aitroops_f14","aitroops_f15"}
            ruleNum = 10
        elseif self.version and self.version == 6 then
            cfgTb = {"minister_p1","minister_p2","minister_mf1","minister_p3","minister_p4","minister_sf301"}
            ruleNum = 6
        elseif self.version and self.version == 10 then
            cfgTb = {"airship_p2","airship_p3","airship_p6","airship_p7","airship_p8","airship_p9","airship_p10","airship_p11"}
            ruleNum = 3
        elseif self.version and self.version == 11 then
            cfgTb = {"props_p6961","memoir_p1","memoir_pcost","memoir_scost"}
            ruleNum = 4
        elseif self.version and self.version == 12 then
            cfgTb = {"airship_p2","airship_p3","airship_p6","airship_p7","airship_p8","airship_p9","airship_p10","airship_p11"}
            ruleNum = 8
        end
        for i=1,ruleNum do
            if self.version ~= nil and self.version == 1 then
                descLb = GetTTFLabelWrap(getlocal("ac_zlhk_rule2_"..i,scoreCfg[cfgTb[i]]),fontSize,CCSizeMake(cellW-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                cellH = cellH + descLb:getContentSize().height + 10
            elseif self.version and self.version > 1 then
                descLb = GetTTFLabelWrap(getlocal("ac_zlhk_rule2_"..i.."_v"..self.version,scoreCfg[cfgTb[i]]),fontSize,CCSizeMake(cellW-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                cellH = cellH + descLb:getContentSize().height + 10
            end
        end
    end
    return cellH
end

function acZlhkTab2:initCell(cell,idx)
    local cellW = 608
    local cellH = self:getCellHeight(idx)
    local titleStr
    local fontSize = G_getLS(20,18)
    local posX,posY = 20,10
    local descLb,descStr
    if idx == 1 then
        local scoreCfg = acZlhkVoApi:getScoreCfg()
        local cfgTb
        local ruleNum = 4
        if self.version ~= nil and self.version == 1 then
            cfgTb = {"ax1","ax11","ax12","ax21"}
        elseif self.version and self.version == 2 then
            cfgTb = {"exp","r1","r2",""}
        elseif self.version and self.version == 3 then
            cfgTb = {"b1","b5","",""}
        elseif self.version and self.version == 4 then
            cfgTb = {"elite_p1","elite_p2","elite_p6",""}
        elseif self.version and self.version == 5 then
            cfgTb = {"aitroops_exp","aitroops_p1","aitroops_p2","aitroops_p3","aitroops_p4","aitroops_f11","aitroops_f12","aitroops_f13","aitroops_f14","aitroops_f15"}
            ruleNum = 10
        elseif self.version and self.version == 6 then
            cfgTb = {"minister_p1","minister_p2","minister_mf1","minister_p3","minister_p4","minister_sf301"}
            ruleNum = 6
        elseif self.version and self.version == 10 then
            cfgTb = {"airship_p2","airship_p3","airship_p6","airship_p7","airship_p8","airship_p9","airship_p10","airship_p11"}
            ruleNum = 3
        elseif self.version and self.version == 11 then
            cfgTb = {"props_p6961","memoir_p1","memoir_pcost","memoir_scost"}
            ruleNum = 4
        elseif self.version and self.version == 12 then
            cfgTb = {"airship_p2","airship_p3","airship_p6","airship_p7","airship_p8","airship_p9","airship_p10","airship_p11"}
            ruleNum = 8
        end
        for i=ruleNum,1,-1 do
            if self.version ~= nil and self.version == 1 then
                descLb = GetTTFLabelWrap(getlocal("ac_zlhk_rule2_"..i,scoreCfg[cfgTb[i]]),fontSize,CCSizeMake(cellW-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            elseif self.version and self.version > 1 then
                descLb = GetTTFLabelWrap(getlocal("ac_zlhk_rule2_"..i.."_v"..self.version,scoreCfg[cfgTb[i]]),fontSize,CCSizeMake(cellW-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            end
            posY = posY + descLb:getContentSize().height
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(ccp(posX+20,posY))
            cell:addChild(descLb)
            posY = posY + 10
        end
    end
    if idx == 4 then
        if self.version ~= nil and self.version == 1 then
            descStr = getlocal("ac_zlhk_rule5",{acZlhkVoApi:getRewardGetLimit()})
        elseif self.version and self.version > 1 then
            descStr = getlocal("ac_zlhk_rule5_v"..self.version,{acZlhkVoApi:getRewardGetLimit()})
        end
    elseif idx == 5 then
        if self.version ~= nil and self.version == 1 then
            descStr = getlocal("ac_zlhk_rule6",{acZlhkVoApi:getAllianceRankLimit(),acZlhkVoApi:getRankNumLimit(2)})
        elseif self.version and self.version > 1 then
            descStr = getlocal("ac_zlhk_rule6_v"..self.version,{acZlhkVoApi:getAllianceRankLimit(),acZlhkVoApi:getRankNumLimit(2)})
        end
    else
        if self.version ~= nil and self.version == 1 then
            descStr = getlocal("ac_zlhk_rule"..(idx+1))
        elseif self.version and self.version > 1 then
            descStr = getlocal("ac_zlhk_rule"..(idx+1).."_v"..self.version)
        end
    end
    descLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(cellW-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    posY = posY + descLb:getContentSize().height
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(ccp(posX,posY))
    cell:addChild(descLb)
end

function acZlhkTab2:update()

end

function acZlhkTab2:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil
    self.tv = nil
end




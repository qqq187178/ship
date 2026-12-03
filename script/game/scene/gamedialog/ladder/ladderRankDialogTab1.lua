ladderRankDialogTab1={}
function ladderRankDialogTab1:new(tabType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tabType=tabType--1是个人天梯吧，2是军团天梯榜
    nc.personLadderList={}--个人天梯排行榜数据
    nc.allianceLadderList={}--军团天梯排行榜数据
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceActiveImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")
    return nc
end


function ladderRankDialogTab1:init(layerNum)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    self:refreshDialog()
    return self.bgLayer
end

function ladderRankDialogTab1:refreshDialog()
    if self.containerSp then
        self.containerSp:removeFromParentAndCleanup(true)
        self.containerSp=nil
    end
    self.containerSp=CCSprite:create()
    self.containerSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    self.containerSp:setAnchorPoint(ccp(0.5,0.5))
    self.containerSp:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.containerSp)

    local titleBgSp=CCSprite:createWithSpriteFrameName("ladder_title_bg.png")
    titleBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95))
    titleBgSp:setAnchorPoint(ccp(0.5,1))
    self.containerSp:addChild(titleBgSp)

    local titleLb = GetTTFLabelWrap(ladderVoApi:getServerWarSeasonTitle(),22,CCSizeMake(titleBgSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(getCenterPoint(titleBgSp))
    titleBgSp:addChild(titleLb)

    self:initTableView()
end

--设置对话框里的tableView
function ladderRankDialogTab1:initTableView()
    self:getData()
    local topBgH = 150
    local topBgW = self.bgLayer:getContentSize().width-40
    local topY = self.bgLayer:getContentSize().height-95-45-10
    local cupH = 320
    local cupY = topY-cupH/2
    local tvH = cupY-cupH/2-70-topBgH-105
    local tvY = 92+topBgH+10
    self:initTop(topBgW,topBgH,topY)
    self:initCup(topBgW,cupH,cupY)
    self:initRankList(topBgW,tvH,tvY)

    local descStr = getlocal("ladderRank_desc2")
    local descLb=GetTTFLabelWrap(descStr,22,CCSizeMake(topBgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(ccp(40,45))
    descLb:setAnchorPoint(ccp(0,0.5))
    self.containerSp:addChild(descLb)

    self:initMaskSp()
end

function ladderRankDialogTab1:initMaskSp()
    local isShow,leftTime=ladderVoApi:ifCountingScore()
    if self.maskSp==nil and isShow==true then
        local function tmpFunc()
        end
        local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,2,2),tmpFunc)
        maskSp:setContentSize(CCSizeMake(self.containerSp:getContentSize().width-40,self.containerSp:getContentSize().height-140))
        self.containerSp:addChild(maskSp,7)
        maskSp:setAnchorPoint(ccp(0.5,0))
        maskSp:setOpacity(130)
        maskSp:setPosition(ccp((self.containerSp:getContentSize().width)/2,0))
        self.maskSp=maskSp
        maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
        
        -- 背景尺寸
        local bgSize = CCSizeMake(G_VisibleSizeWidth-100,200)
        local blackBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelMask.png",CCRect(115, 15, 1, 1),function()end)
        blackBgSp:setContentSize(bgSize)
        blackBgSp:setAnchorPoint(ccp(0.5,0.5))
        blackBgSp:setPosition(ccp(maskSp:getContentSize().width/2,maskSp:getContentSize().height/2))
        maskSp:addChild(blackBgSp)

        local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
        lineTop:setScaleX(bgSize.width/lineTop:getContentSize().width)
        lineTop:setPosition(bgSize.width/2, bgSize.height)
        blackBgSp:addChild(lineTop)

        local lineButtom = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
        lineButtom:setScaleX(bgSize.width/lineButtom:getContentSize().width)
        lineButtom:setPosition(bgSize.width/2,0)
        blackBgSp:addChild(lineButtom)

        local descLb=GetTTFLabelWrap(getlocal("ladder_count_desc"),28,CCSizeMake(blackBgSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setPosition(ccp(blackBgSp:getContentSize().width/2,blackBgSp:getContentSize().height/2+20))
        blackBgSp:addChild(descLb)
        local timeLb=GetTTFLabelWrap(getlocal("costTime1",{G_getTimeStr(leftTime)}),28,CCSizeMake(blackBgSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        timeLb:setPosition(ccp(blackBgSp:getContentSize().width/2,descLb:getPositionY()-descLb:getContentSize().height-5))
        blackBgSp:addChild(timeLb)
        self.timeLb=timeLb
        blackBgSp:setVisible(false)
        local function callBack( ... )
            blackBgSp:setVisible(true)
        end
        local delay=CCDelayTime:create(0.2)
        local callFunc=CCCallFunc:create(callBack)
        local scaleTo1=CCScaleTo:create(0.1, 1.3);
        local scaleTo2=CCScaleTo:create(0.07, 1);

        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(scaleTo1)
        acArr:addObject(scaleTo2)
        local seq=CCSequence:create(acArr)
        blackBgSp:runAction(seq)
        
    else
        if isShow==true then
            if self.maskSp then
                self.maskSp:setVisible(true)
            end
            if self.timeLb then
                self.timeLb:setString(getlocal("costTime1",{G_getTimeStr(leftTime)}))
            end
        else
            if self.maskSp then
                self.maskSp:setVisible(false)
                self.maskSp=nil
                local function callbackHandler(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.ladder then
                            if self.tabType==1 then
                                ladderVoApi.lastRequestTime1=base.serverTime
                            else
                                ladderVoApi.lastRequestTime2=base.serverTime
                            end
                        end
                        self:refreshDialog()
                    end
                end
                socketHelper:getLadderRank(self.tabType,callbackHandler)
            end
        end
    end
end

function ladderRankDialogTab1:refreshData()
    self:getData()

end

-- 初始化顶部区域
function ladderRankDialogTab1:initTop(topBgW,topBgH,topY)
    
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell.png",CCRect(63, 63, 2, 2),function()end)
    topBg:setContentSize(CCSizeMake(topBgW,topBgH))
    self.containerSp:addChild(topBg,2)
    topBg:setAnchorPoint(ccp(0.5,0))
    topBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,93))

    local totalScore,score1,score2,score3,score4,myRank = ladderVoApi:getMyselfInfo()
    local myTotalScoreNameLb=GetTTFLabel(getlocal("ladderRank_myscore"),23)
    if self.tabType==2 then
        myTotalScoreNameLb=GetTTFLabel(getlocal("ladderRank_alliancescore"),23)
        totalScore,score1,score2,score3,score4,myRank = ladderVoApi:getMyAllianceInfo()
    end
    myTotalScoreNameLb:setPosition(ccp(20,topBgH-30))
    topBg:addChild(myTotalScoreNameLb)
    myTotalScoreNameLb:setAnchorPoint(ccp(0,0.5))
    local myTotalScoreLb=GetTTFLabel(totalScore.."",23)
    myTotalScoreLb:setPosition(ccp(myTotalScoreNameLb:getPositionX()+myTotalScoreNameLb:getContentSize().width,topBgH-30))
    topBg:addChild(myTotalScoreLb)
    myTotalScoreLb:setAnchorPoint(ccp(0,0.5))
    myTotalScoreLb:setColor(G_ColorYellow)


    local myRankLb=GetTTFLabel("："..myRank,23)
    myRankLb:setPosition(ccp(topBgW/2+80,topBgH-30))
    topBg:addChild(myRankLb)
    myRankLb:setAnchorPoint(ccp(1,0.5))
    myRankLb:setColor(G_ColorYellow)
    local myRankNameLb=GetTTFLabel(getlocal("alliance_scene_rank"),23)
    myRankNameLb:setPosition(ccp(myRankLb:getPositionX()-myRankLb:getContentSize().width,topBgH-30))
    topBg:addChild(myRankNameLb)
    myRankNameLb:setAnchorPoint(ccp(1,0.5))

    local showWarIdList = ladderVoApi.showWarIdList
    local lbPosArr={}
    if SizeOfTable(showWarIdList)>2 then
        lbPosArr={{x=20,y=topBgH-80},{x=topBgW/2,y=topBgH-80},{x=20,y=topBgH-110},{x=topBgW/2,y=topBgH-110}}
    else
        lbPosArr={{x=20,y=topBgH-95},{x=topBgW/2,y=topBgH-95}}
    end
    local index = 1
    for i=1,5 do
        if showWarIdList[tostring(i)] then
            local scoreStr = ""
            if self.tabType==1 then
                scoreStr = ladderVoApi:getWarNameById(i).."："..ladderVoApi:getMyselfInfoBySid(i)
            else
                scoreStr = ladderVoApi:getWarNameById(i).."："..ladderVoApi:getMyAllianceInfoBySid(i)
            end
            local score1Lb=GetTTFLabelWrap(scoreStr,23,CCSizeMake(topBgW/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            score1Lb:setPosition(ccp(lbPosArr[index].x,lbPosArr[index].y))
            topBg:addChild(score1Lb)
            score1Lb:setAnchorPoint(ccp(0,0.5))
            index=index+1
        end
    end

    local function clickHandler( ... )
        ladderVoApi:openScoreDialog(self.tabType,self.layerNum+1)
    end
    local searchBtn=GetButtonItem("ladder_check_btn.png","ladder_check_btn_down.png","ladder_check_btn_down.png",clickHandler,101,nil,nil)
    searchBtn:setAnchorPoint(ccp(0.5,0.5))
    searchBtn:setScale(0.8)
    local searchBtnMenu=CCMenu:createWithItem(searchBtn)
    searchBtnMenu:setPosition(ccp(topBgW-searchBtn:getContentSize().width/2-10,topBgH-100))
    searchBtnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    topBg:addChild(searchBtnMenu,2)

end

-- 初始化奖杯区域
function ladderRankDialogTab1:initCup(cupW,cupH,cupY)

    local ladderRewardBg=CCSprite:create()
    ladderRewardBg:setContentSize(CCSizeMake(cupW-6,cupH))
    ladderRewardBg:setPosition(ccp((self.bgLayer:getContentSize().width)/2,cupY))
    self.containerSp:addChild(ladderRewardBg)

    local cupPosX = ladderRewardBg:getContentSize().width/2
    local cupPosY = ladderRewardBg:getContentSize().height-5
    local cupSpTb = {}
    for k=1,3,1 do

        local cupSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_top_"..k..".png",CCRect(113,179,2,2),function()end)
        cupSp:setContentSize(CCSizeMake(cupSp:getContentSize().width,cupSp:getContentSize().height+30))
        cupSp:setAnchorPoint(ccp(0.5,1))
        cupSp:setPosition(ccp(cupPosX,cupPosY))
        ladderRewardBg:addChild(cupSp)

        cupPosX = ladderRewardBg:getContentSize().width/2 + math.pow(-1,k)*195
        cupPosY = ladderRewardBg:getContentSize().height-5 - k*20

        cupSpTb[k] = cupSp

        local rankNameLb=GetTTFLabelWrap(getlocal("serverwar_rank_"..k),24,CCSizeMake(cupSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-bold")
        rankNameLb:setAnchorPoint(ccp(0.5,1))
        rankNameLb:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-15))
        if k==1 then
            rankNameLb:setColor(ccc3(163,95,15))
        elseif k==2 then
            rankNameLb:setColor(ccc3(53,81,103))
        elseif k==3 then
            rankNameLb:setColor(ccc3(112,55,55))
        end
        cupSp:addChild(rankNameLb,1)
    end

    local ladderList=self.personLadderList
    if self.tabType==2 then
        ladderList=self.allianceLadderList
    end
    local servername1,name1,score1 = "",getlocal("ladderRank_noRank"),""
    local servername2,name2,score2 = "",getlocal("ladderRank_noRank"),""
    local servername3,name3,score3 = "",getlocal("ladderRank_noRank"),""
    local posX1,posY1=cupSpTb[1]:getContentSize().width/2,cupSpTb[1]:getContentSize().height-190
    local posX2,posY2=cupSpTb[2]:getContentSize().width/2,cupSpTb[2]:getContentSize().height-190
    local posX3,posY3=cupSpTb[3]:getContentSize().width/2,cupSpTb[3]:getContentSize().height-190
    local expiration_timeStr,isShowRank = ladderVoApi:getLadderEndTime()
    local expiration_time = getlocal("ladderRank_expiration_time",{expiration_timeStr})
    if expiration_timeStr==0 then
        expiration_time=getlocal("ladder_season_endtime")
    end

    -- 头像、军团旗帜
    local picTb = {}

    for i=1,3 do
        if ladderList and ladderList[i] then
            if i==1 then
                servername1,name1,score1,picTb[i]=ladderList[i].servername,ladderList[i].name,ladderList[i].score,ladderList[i].pic
            elseif i==2 then
                servername2,name2,score2,picTb[i]=ladderList[i].servername,ladderList[i].name,ladderList[i].score,ladderList[i].pic
            elseif i==3 then
                servername3,name3,score3,picTb[i]=ladderList[i].servername,ladderList[i].name,ladderList[i].score,ladderList[i].pic
            end
        end    
    end

    -- 头像、军团旗帜
    if self.tabType==1 then
        for k,v in pairs(cupSpTb) do

            if picTb[k]==nil then
                -- 没头像,问号
                local questionSp = CCSprite:createWithSpriteFrameName("ladder_unkown.png")
                questionSp:setPosition(v:getContentSize().width/2,v:getContentSize().height-105)
                v:addChild(questionSp)
            else
                local headPicName = picTb[k][1]
                local photoBoxAdd = picTb[k][2]

                local photoBg = playerVoApi:getPlayerPhotoSpGroup(headPicName,photoBoxAdd,"changePicBg.png",nil,nil,"playerPhoto_defaultBox.png")
                photoBg:setAnchorPoint(ccp(0.5,0.5))
                photoBg:setPosition(v:getContentSize().width/2,v:getContentSize().height-105)
                v:addChild(photoBg)
                photoBg:setScale(90/photoBg:getContentSize().height)
            end
        end

    elseif self.tabType==2 then

        for k,v in pairs(cupSpTb) do

            local allainceName 
            if picTb[k]==nil or picTb[k]=="" then -- 军团未设置旗帜，则获取名字来生成
                if k==1 then
                    allainceName = name1
                elseif k==2 then
                    allainceName = name2
                elseif k==3 then
                    allainceName = name3
                end
                if allainceName~=getlocal("ladderRank_noRank") then
                    picTb[k] = allianceFlagVoApi:getDefaultFlag(allainceName)
                end
            end

            if picTb[k] then
                local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(picTb[k][1],picTb[k][2],picTb[k][3],picTb[k][4])
                if allianceSp then
                    allianceSp:setScale(90/allianceSp:getContentSize().height)
                    allianceSp:setAnchorPoint(ccp(0.5,0.5))
                    allianceSp:setPosition(ccp(v:getContentSize().width/2,v:getContentSize().height-115))
                    v:addChild(allianceSp)

                    allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                    allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                    allianceSp:addChild(allianceIcon,1)

                    local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                    pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
                    pole:setAnchorPoint(ccp(0.5,1))
                    allianceSp:addChild(pole,-1)
                end
            else
                local questionSp = CCSprite:createWithSpriteFrameName("ladder_unkown.png")
                questionSp:setPosition(v:getContentSize().width/2,v:getContentSize().height-105)
                v:addChild(questionSp)
            end
        end
    end

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local nameStr = getlocal("RankScene_name")
    if self.tabType==2 then
        nameStr = getlocal("alliance_list_scene_alliance_name")
    end

    local lbTab={
        {servername1,fontSize,ccp(0.5,0.5),ccp(posX1,posY1),cupSpTb[1],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {name1,fontSize,ccp(0.5,0.5),ccp(posX1,posY1-30),cupSpTb[1],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {score1,fontSize,ccp(0.5,0.5),ccp(posX1,posY1-60),cupSpTb[1],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {servername2,fontSize,ccp(0.5,0.5),ccp(posX2,posY2),cupSpTb[2],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {name2,fontSize,ccp(0.5,0.5),ccp(posX2,posY2-30),cupSpTb[2],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {score2,fontSize,ccp(0.5,0.5),ccp(posX2,posY2-60),cupSpTb[2],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {servername3,fontSize,ccp(0.5,0.5),ccp(posX3,posY3),cupSpTb[3],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {name3,fontSize,ccp(0.5,0.5),ccp(posX3,posY3-30),cupSpTb[3],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {score3,fontSize,ccp(0.5,0.5),ccp(posX3,posY3-60),cupSpTb[3],3,G_ColorWhite,CCSize(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {expiration_time,fontSize,ccp(0.5,0.5),ccp(self.containerSp:getContentSize().width/2,cupY-cupH/2-7),self.containerSp,3,G_ColorRed,CCSize(cupW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {getlocal("alliance_scene_rank"),fontSize,ccp(0.5,0.5),ccp(70,cupY-cupH/2-45),self.containerSp,3,G_ColorGreen2,CCSize(cupW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {getlocal("serverwar_server_name"),fontSize,ccp(0.5,0.5),ccp(220,cupY-cupH/2-45),self.containerSp,3,G_ColorGreen2,CCSize(cupW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {nameStr,fontSize,ccp(0.5,0.5),ccp(420,cupY-cupH/2-45),self.containerSp,3,G_ColorGreen2,CCSize(cupW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        {getlocal("ladderRank_score"),fontSize,ccp(0.5,0.5),ccp(560,cupY-cupH/2-45),self.containerSp,3,G_ColorGreen2,CCSize(cupW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter},
        
    }
    for k,v in pairs(lbTab) do
        local key,size,anchorPoint,position,parent,zOrder,color,dimensions,hAlignment,vAlignment=v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],v[9],v[10]
        local lb=GetAllTTFLabel(key,size,anchorPoint,position,parent,zOrder,color,dimensions,hAlignment,vAlignment)
    end

    local titleBgSp=CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    titleBgSp:setAnchorPoint(ccp(0.5,0.5))
    titleBgSp:setPosition(ccp(self.containerSp:getContentSize().width/2,cupY-cupH/2-45))
    titleBgSp:setScaleX(1.1)
    self.containerSp:addChild(titleBgSp)
end

-- 初始化排行榜列表
function ladderRankDialogTab1:initRankList(topBgW,tvH,tvY)

    local descBg = CCSprite:create()
    descBg:setContentSize(CCSizeMake(topBgW-10,tvH))
    descBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,tvY))
    descBg:setAnchorPoint(ccp(0.5,0))
    self.containerSp:addChild(descBg)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(topBgW,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,tvY))
    self.containerSp:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(10)

    local listNum = #self.personLadderList
    if self.tabType==2 then
        listNum = #self.allianceLadderList
    end
    if listNum<=0 then
        local noDataDescLb=GetTTFLabelWrap(getlocal("ladder_hof_desc1"),30,CCSizeMake(topBgW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noDataDescLb:setPosition(ccp((topBgW-10)/2,tvH/2))
        descBg:addChild(noDataDescLb)
        noDataDescLb:setColor(G_ColorGray)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function ladderRankDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local listNum = #self.personLadderList
        if self.tabType==2 then
            listNum = #self.allianceLadderList
        end
        if listNum>3 then
            listNum=listNum-3
        end
        return listNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,60)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local ladderList=self.personLadderList
        if self.tabType==2 then
            ladderList = self.allianceLadderList
        end
        if #ladderList>3 and ladderList[idx+4] then
            local itemVO = ladderList[idx+4]
            local lbY = 30

            local fontSize = 22
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 20
            end
            local fontColor = ccc3(211,211,211)

            local rankLb=GetTTFLabelWrap(itemVO.rank.."",fontSize,CCSizeMake(50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            rankLb:setPosition(ccp(48,lbY))
            rankLb:setColor(fontColor)
            cell:addChild(rankLb)

            local serverNameLb=GetTTFLabelWrap(itemVO.servername,fontSize,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            serverNameLb:setPosition(ccp(200,lbY))
            serverNameLb:setColor(fontColor)
            cell:addChild(serverNameLb)

            local nameLb=GetTTFLabelWrap(itemVO.name,fontSize,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLb:setPosition(ccp(405,lbY))
            nameLb:setColor(fontColor)
            cell:addChild(nameLb)

            local scoreLb=GetTTFLabelWrap(itemVO.score.."",25,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            scoreLb:setPosition(ccp(540,lbY))
            scoreLb:setColor(fontColor)
            cell:addChild(scoreLb)

            local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell_line.png",CCRect(39, 1, 1, 1),function()end)
            lineSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-55,lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0.5,0))
            lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2-20,0))
            cell:addChild(lineSp)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
           
    elseif fn=="ccScrollEnable" then
    end
end

function ladderRankDialogTab1:getData()
    self.personLadderList=ladderVoApi:getPersonLadderList() or {}
    self.allianceLadderList=ladderVoApi:getAllianceLadderList() or {}
end

function ladderRankDialogTab1:tick()
    self:initMaskSp()
end

function ladderRankDialogTab1:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhotoChange.pvr.ccz")
end
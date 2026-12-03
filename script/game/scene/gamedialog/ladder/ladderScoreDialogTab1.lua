ladderScoreDialogTab1={}
function ladderScoreDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.personScoreDetailList={}--个人天梯积分详情
    nc.allianceScoreDetailList={}--军团天梯积分详情

    return nc
end


function ladderScoreDialogTab1:init(layerNum,tabType)
    self.tabType=tabType--1是个人天梯吧，2是军团天梯榜
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    self:refreshDialog()
    return self.bgLayer
end

function ladderScoreDialogTab1:refreshDialog()
    if self.containerSp then
        self.containerSp:removeFromParentAndCleanup(true)
        self.containerSp=nil
    end
    self.containerSp=CCSprite:create()
    self.containerSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    self.containerSp:setAnchorPoint(ccp(0.5,0.5))
    self.containerSp:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.containerSp)

    self:initTableView()
end



function ladderScoreDialogTab1:initMaskSp()
    local isShow,leftTime=ladderVoApi:ifCountingScore()
    if self.maskSp==nil and isShow==true then
        local function tmpFunc()
        end
        local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,2,2),tmpFunc)
        maskSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-156))
        self.containerSp:addChild(maskSp,7)
        maskSp:setAnchorPoint(ccp(0.5,0))
        maskSp:setOpacity(130)
        maskSp:setPosition(ccp((self.bgLayer:getContentSize().width)/2,0))
        self.maskSp=maskSp
        maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
        local blackBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),tmpFunc)
        blackBgSp:setContentSize(CCSizeMake(self.maskSp:getContentSize().width-100,200))
        maskSp:addChild(blackBgSp)
        blackBgSp:setPosition(ccp((maskSp:getContentSize().width)/2,self.bgLayer:getContentSize().height/2+50))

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
                                ladderVoApi.lastRequestTime3=base.serverTime
                            else
                                ladderVoApi.lastRequestTime4=base.serverTime
                            end
                        end
                        self:refreshDialog()
                    end
                end
                socketHelper:getLadderLog(self.tabType,callbackHandler)
            end
        end
    end
end

--设置对话框里的tableView
function ladderScoreDialogTab1:initTableView()
    self:getData()
    local topBgW = G_VisibleSizeWidth-40
    local tvH = G_VisibleSizeHeight-95-92-60-10
    local tvY = 92+60+5
    self:initRankList(topBgW,tvH,tvY)

    local descStr = getlocal("ladderRank_desc3")
    local descLb=GetTTFLabelWrap(descStr,22,CCSizeMake(topBgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(ccp(G_VisibleSizeWidth/2,92+30))
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setColor(ccc3(243,209,92))
    self.containerSp:addChild(descLb)
end

-- 初始化排行榜列表
function ladderScoreDialogTab1:initRankList(topBgW,tvH,tvY)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(topBgW,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,tvY))
    self.containerSp:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(10)
    local listNum = 0
    if self.tabType==2 and self.allianceScoreDetailList then
        listNum = SizeOfTable(self.allianceScoreDetailList)
    elseif self.tabType==1 and self.personScoreDetailList then
        listNum = SizeOfTable(self.personScoreDetailList)
    end
    if listNum<=0 then
        local noDataDescLb=GetTTFLabelWrap(getlocal("ladder_hof_desc1"),30,CCSizeMake(topBgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noDataDescLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,tvY+tvH/2))
        self.containerSp:addChild(noDataDescLb)
        noDataDescLb:setColor(G_ColorGray)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function ladderScoreDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local listNum = 0
        if self.tabType==2 and self.allianceScoreDetailList then
            listNum = SizeOfTable(self.allianceScoreDetailList)
        elseif self.tabType==1 and self.personScoreDetailList then
            listNum = SizeOfTable(self.personScoreDetailList)
        end
        return listNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,180)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellW = self.bgLayer:getContentSize().width-40
        local cellH = 175
        local gapH=30
        local ladderList=self.personScoreDetailList
        if self.tabType==2 then
            ladderList = self.allianceScoreDetailList
        end
        if ladderList and ladderList[idx+1] then
            local itemVO = ladderList[idx+1]
            local itemBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell.png",CCRect(63, 63, 2, 2),function ()end)
            itemBgSp:setContentSize(CCSizeMake(cellW,cellH))
            itemBgSp:setPosition(ccp(cellW/2,cellH/2))
            cell:addChild(itemBgSp)

            local fontSize = 22
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 20
            end

            local timeLb=GetTTFLabelWrap(G_getDataTimeStr(itemVO.st),fontSize,CCSizeMake(220,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
            timeLb:setPosition(ccp(cellW-25,cellH-32))
            timeLb:setAnchorPoint(ccp(1,0.5))
            cell:addChild(timeLb,2)

            if itemVO.rtype==1 then

                local subTitleLb=GetTTFLabelWrap(ladderVoApi:getWarNameById(itemVO.r),fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                subTitleLb:setAnchorPoint(ccp(0,0.5))
                subTitleLb:setPosition(ccp(25,cellH-32))
                cell:addChild(subTitleLb)

                local picHeight = 70
                local picPosX = 0
                local picPosY = (cellH-50)/2
                for k=1,2,1 do
                    if itemVO.name2==nil and k==2 then
                        do break end
                    end
                    if itemVO["pic"..k] then
                        if k==1 then
                            picPosX = picHeight/2+10
                        else
                            picPosX = cellW - picHeight/2-10
                        end
                        if self.tabType==1 then
                            local headPicName = itemVO["pic"..k][1]
                            local photoBoxAdd = itemVO["pic"..k][2]

                            local photoBg = CCSprite:createWithSpriteFrameName("player_photoBg.png")
                            photoBg:setAnchorPoint(ccp(0.5,0.5))
                            photoBg:setPosition(picPosX,picPosY)
                            photoBg:setOpacity(0)
                            cell:addChild(photoBg)
                            photoBg:setScale(picHeight/photoBg:getContentSize().height)

                            -- local photoBg1 = CCSprite:createWithSpriteFrameName("playerPhoto_defaultBox.png")
                            local photoBg1 = playerVoApi:getPlayerPhotoSpGroup(headPicName,photoBoxAdd,nil,nil,nil,"playerPhoto_defaultBox.png")
                            photoBg1:setAnchorPoint(ccp(0.5,0.5))
                            photoBg1:setPosition(ccp(photoBg:getContentSize().width/2,photoBg:getContentSize().height/2))
                            photoBg:addChild(photoBg1,2)

                            local photoBg2 = CCSprite:createWithSpriteFrameName("changePicBg.png")
                            photoBg2:setAnchorPoint(ccp(0.5,0.5))
                            photoBg2:setPosition(ccp(photoBg:getContentSize().width/2,photoBg:getContentSize().height/2))
                            photoBg2:setScale((photoBg1:getContentSize().height-6)/photoBg2:getContentSize().height)
                            photoBg:addChild(photoBg2,1)

                            
                            -- local iconSp=playerVoApi:getPlayerPhotoSpById(headPicName)--新版人物头像
                            -- iconSp:setAnchorPoint(ccp(0.5,0.5))
                            -- iconSp:setPosition(ccp(photoBg1:getContentSize().width/2,photoBg1:getContentSize().height/2))
                            -- iconSp:setScale((photoBg1:getContentSize().height-32)/iconSp:getContentSize().height)
                            -- photoBg1:addChild(iconSp,1)

                            
                            -- if photoBoxAdd then
                            --     local posTb = {ccp(iconSp:getPositionX(),iconSp:getPositionY()),ccp(iconSp:getPositionX()-75,iconSp:getPositionY()+75)}
                            --     local photoBoxSp = playerVoApi:createPhotoOthers(photoBoxAdd,posTb,photoBg1:getContentSize().width-14,2,photoBg1)
                            --     if photoBoxSp then
                            --         photoBg1:setOpacity(0)
                            --     end
                            -- end

                        elseif self.tabType==2 then

                            local allianceFlag = nil
                            if itemVO["pic"..k]==nil or itemVO["pic"..k]=="" then
                                allianceFlag = allianceFlagVoApi:getDefaultFlag(itemVO["name"..k])
                            else
                                allianceFlag = itemVO["pic"..k]
                            end

                            local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceFlag[1],allianceFlag[2],allianceFlag[3],allianceFlag[4])
                            if allianceSp then
                                allianceSp:setScale(picHeight/allianceSp:getContentSize().height)
                                allianceSp:setAnchorPoint(ccp(0.5,0.5))
                                allianceSp:setPosition(ccp(picPosX,picPosY))
                                cell:addChild(allianceSp)

                                allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                                allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                                allianceSp:addChild(allianceIcon,1)

                                local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                                pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
                                pole:setAnchorPoint(ccp(0.5,1))
                                allianceSp:addChild(pole,-1)
                            end
                        end
                    end
                end

                local lbX = 5+picHeight+5
                local fontColor = ccc3(205,253,255)
                -- 玩家1
                local servernameLb1=GetTTFLabelWrap(GetServerNameByID(itemVO.sid1),fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                servernameLb1:setAnchorPoint(ccp(0,0.5))
                servernameLb1:setPosition(ccp(lbX,picPosY+picHeight/2))
                servernameLb1:setColor(fontColor)
                cell:addChild(servernameLb1,3)

                local nameLb1=GetTTFLabelWrap(itemVO.name1,fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                nameLb1:setAnchorPoint(ccp(0,0.5))
                nameLb1:setPosition(ccp(lbX,picPosY))
                nameLb1:setColor(fontColor)
                cell:addChild(nameLb1,3)

                local scoreLb1=GetTTFLabel(itemVO.score1,fontSize)
                scoreLb1:setAnchorPoint(ccp(0,0.5))
                scoreLb1:setPosition(ccp(lbX,picPosY-picHeight/2))
                cell:addChild(scoreLb1,3)

                local addScroeStr1 = "("..tonumber(itemVO.addscore1)..")"
                if itemVO.addscore1>0 then
                    addScroeStr1 = "(+"..tonumber(itemVO.addscore1)..")"
                end
                local addScoreLb1=GetTTFLabelWrap(addScroeStr1,fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                addScoreLb1:setAnchorPoint(ccp(0,0.5))
                addScoreLb1:setPosition(ccp(scoreLb1:getPositionX()+scoreLb1:getContentSize().width+3,scoreLb1:getPositionY()+2))
                cell:addChild(addScoreLb1,3)
                if itemVO.addscore1>0 then
                    addScoreLb1:setColor(G_ColorKillRaceVictory)
                else
                    addScoreLb1:setColor(G_ColorKillRaceLose)
                end

                local server2Str = ""
                if itemVO.sid2~=0 then
                    server2Str = GetServerNameByID(itemVO.sid2)
                end
                -- 玩家2
                local servernameLb2=GetTTFLabelWrap(server2Str,fontSize,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                servernameLb2:setAnchorPoint(ccp(1,0.5))
                servernameLb2:setPosition(ccp(cellW-lbX,picPosY+picHeight/2))
                servernameLb2:setColor(fontColor)
                cell:addChild(servernameLb2,3)
                
                local name2
                if itemVO.name2==nil then
                    name2=getlocal("world_war_battle_empty")
                else
                    name2=itemVO.name2
                end
                local nameLb2=GetTTFLabelWrap(name2,fontSize,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                nameLb2:setAnchorPoint(ccp(1,0.5))
                nameLb2:setPosition(ccp(cellW-lbX,picPosY))
                nameLb2:setColor(fontColor)
                cell:addChild(nameLb2,3)

                local scoreLb2=GetTTFLabel(itemVO.score2,fontSize)
                scoreLb2:setAnchorPoint(ccp(1,0.5))
                scoreLb2:setPosition(ccp(cellW-lbX,picPosY-picHeight/2))
                cell:addChild(scoreLb2,3)

                local addScroeStr2 = "("..tonumber(itemVO.addscore2)..")"
                if itemVO.addscore2>0 then
                    addScroeStr2 = "(+"..tonumber(itemVO.addscore2)..")"
                end
                local addScoreLb2=GetTTFLabelWrap(addScroeStr2,fontSize,CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                addScoreLb2:setAnchorPoint(ccp(1,0.5))
                addScoreLb2:setPosition(ccp(scoreLb2:getPositionX()-scoreLb2:getContentSize().width-3,scoreLb2:getPositionY()+2))
                cell:addChild(addScoreLb2,3)
                if itemVO.addscore2>0 then
                    addScoreLb2:setColor(G_ColorKillRaceVictory)
                else
                    addScoreLb2:setColor(G_ColorKillRaceLose)
                end

                local resultStr=""
                local resultColor = G_ColorWhite
                if tonumber(itemVO.addscore1)>tonumber(itemVO.addscore2) then
                    -- 我赢了
                    resultStr=getlocal("fight_content_result_win")
                    if itemVO.r==5 then
                        servernameLb2:setVisible(false)
                        addScoreLb2:setVisible(false)
                        nameLb2:setString(getlocal("ladder_enemy_average"))
                    end
                    resultColor = ccc3(75,226,125)
                else
                    resultStr=getlocal("fight_content_result_defeat")
                    if itemVO.r==5 and itemVO.nb==1 then
                        servernameLb2:setVisible(false)
                        addScoreLb2:setVisible(false)
                        scoreLb2:setVisible(false)
                        nameLb2:setString(getlocal("world_war_battle_empty"))
                    end
                    resultColor = ccc3(249,78,65)
                end
                local resultLb=GetTTFLabelWrap(resultStr,30,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
                resultLb:setPosition(ccp(cellW/2,cellH-80-gapH))
                resultLb:setColor(resultColor)
                cell:addChild(resultLb)
            else

                local subTitleLb=GetTTFLabelWrap(ladderVoApi:getWarNameById(itemVO.r),fontSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
                subTitleLb:setAnchorPoint(ccp(0,0.5))
                subTitleLb:setPosition(ccp(25,cellH-32))
                subTitleLb:setColor(ccc3(101,227,254))
                cell:addChild(subTitleLb)

                local cupSp = CCSprite:createWithSpriteFrameName("ladder_cup.png")
                cupSp:setAnchorPoint(ccp(0,0.5))
                cupSp:setPosition(ccp(10,(cellH-50)/2))
                cell:addChild(cupSp)

                local rankStr=getlocal("serverwar_rank_"..itemVO.rank)
                --军团跨服战特殊处理，34名合并为并列第三，5到8名合并为并列第四
                if(tonumber(itemVO.rtype)==2 and tonumber(itemVO.r)==2)then
                    if(tonumber(itemVO.rank)==3 or tonumber(itemVO.rank)==4)then
                        rankStr=getlocal("rankOne",{3})
                    elseif(tonumber(itemVO.rank)<=8 and tonumber(itemVO.rank)>2)then
                        rankStr=getlocal("rankOne",{4})
                    else
                        rankStr=getlocal("rankOne",{itemVO.rank})
                    end
                else
                    if tonumber(itemVO.rank)>3 then
                        rankStr=getlocal("rankOne",{itemVO.rank})
                    end
                end
                local contentStr1 = ""
                if self.tabType==1 then
                    if itemVO.rtype==2 then
                        contentStr1=getlocal("ladder_score_desc1",{ladderVoApi:getWarNameById(itemVO.r),rankStr,itemVO.addscore1})
                    else
                        contentStr1=getlocal("ladder_score_desc3",{ladderVoApi:getWarNameById(itemVO.r),itemVO.addscore1})
                    end
                else
                    contentStr1=getlocal("ladder_score_desc2",{itemVO.username,ladderVoApi:getWarNameById(itemVO.r),rankStr,itemVO.addscore1})
                end
                local contentLb1=GetTTFLabelWrap(contentStr1,fontSize-2,CCSizeMake(cellW-20-cupSp:getContentSize().width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                contentLb1:setAnchorPoint(ccp(0,0.5))
                contentLb1:setPosition(ccp(cupSp:getPositionX()+cupSp:getContentSize().width+5,cupSp:getPositionY()))
                contentLb1:setColor(ccc3(75,225,125))
                itemBgSp:addChild(contentLb1,3)
            end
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

function ladderScoreDialogTab1:getData()
    self.personScoreDetailList=ladderVoApi:getPersonScoreDetailList()
    self.allianceScoreDetailList=ladderVoApi:getAllianceScoreDetailList()
end

function ladderScoreDialogTab1:tick()
    self:initMaskSp()
end

function ladderScoreDialogTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil
end
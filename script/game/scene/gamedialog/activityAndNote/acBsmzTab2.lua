acBsmzTab2 ={}
function acBsmzTab2:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.callFun=callFun
    return nc;

end

function acBsmzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acBsmzTab2:initTableView()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("ac_wsjkh_time_lb3"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acBsmzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.acEt-86400,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel,lb = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_bsmz_tab2_desc"),25,kCCTextAlignmentLeft)
    lb:setColor(G_ColorYellowPro)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local infoSize=25
        if G_isLongLanguage() then
            infoSize=20
        end
        local td=smallDialog:new()
        local tabStr = nil 
        local rewardTip = self:getRankRewardStr(v)
        print(rewardTip)
        tabStr ={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_bsmz_tab2_info3",{3,vo.extraLimit}),getlocal("ac_bsmz_tab2_info2"),getlocal("ac_bsmz_tab2_info1",{vo.rLimit,vo.section[#vo.section][2]}),"\n",getlocal("shuoming")}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,infoSize,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)

    local my = G_VisibleSize.height-190-150-10
    local titleBkg = CCSprite:createWithSpriteFrameName("achfdz_title_bkg2.png")
    titleBkg:setAnchorPoint(ccp(0,0.5))
    titleBkg:setScale(1.6)
    titleBkg:setPosition(ccp(20,my))
    self.bgLayer:addChild(titleBkg)

    local jfLb=GetTTFLabel(getlocal("ac_bsmz_lb5",{vo.jf}),G_getLS(22,18))
    jfLb:setAnchorPoint(ccp(0, 0.5))
    jfLb:setPosition(ccp(30, my))
    self.bgLayer:addChild(jfLb)
    self.myNumLb=jfLb

    local myRank=vo.currank
    local rankStr= (myRank and myRank>0) and myRank or getlocal("dimensionalWar_out_of_rank")
    local lb_rank=GetTTFLabel(getlocal("ac_Hfdz_task_tab2_lb8",{rankStr}),G_getLS(22,18))
    lb_rank:setAnchorPoint(ccp(0, 0.5))
    lb_rank:setPosition(ccp(jfLb:getPositionX()+jfLb:getContentSize().width+20, my))
    self.bgLayer:addChild(lb_rank)
    self.myRankLb=lb_rank

    local function rewardHandler( )
        local function getRankCallBack( fn,data )
            local ret,sData=base:checkServerData(data)
            if ret ==true then
                acBsmzVoApi:updateData(sData.data.bsmz) 
                FormatItem2(sData.data.bsmz.reward,true,true)
                self:updateUI()
            end
        end
        local vo=acBsmzVoApi:getAcVo()
        local myRank=vo.currank
        socketHelper:bsmz_rankReward(myRank,getRankCallBack)--rank 排名
    end 

    self.rewardBtn = GetButtonItem("ac_bsmz_btn1.png","ac_bsmz_btn2.png","ac_bsmz_btn2.png",rewardHandler,nil,"",25,11)
    self.rewardBtn:setAnchorPoint(ccp(1,0.5))
    self.rewardBtn:setScale(0.8)
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth-30,my))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(rewardMenu,2)
    self.rewardBtn:setEnabled(false)

    local descLb2=GetTTFLabelWrap(getlocal("ac_bsmz_lb6",{vo.extraLimit}),G_getLS(22,18), CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0.5, 0.5))
    descLb2:setColor(ccc3(227,139,105))
    descLb2:setPosition(ccp(G_VisibleSizeWidth*0.5, my-55))
    self.bgLayer:addChild(descLb2)

    --rank1
    local rankBkg1 = CCSprite:createWithSpriteFrameName("ladder_top_1.png")
    rankBkg1:setAnchorPoint(ccp(0.5,1))
    rankBkg1:setPosition(ccp(G_VisibleSizeWidth*0.5,my-90))
    self.bgLayer:addChild(rankBkg1)
    local rw1=rankBkg1:getContentSize().width
    local rh1=rankBkg1:getContentSize().height

    local rankLb1=GetTTFLabel(getlocal("ac_bsmz_rank1"),G_getLS(25,20))
    rankLb1:setAnchorPoint(ccp(0.5, 0.5))
    rankLb1:setPosition(ccp(rw1*0.5, rh1*0.85))
    rankBkg1:addChild(rankLb1)

    local function showRd1()
        G_showReward2(vo.exRank[1],self.layerNum+1,CCSizeMake(600,350),true,getlocal("ac_bsmz_otherAward"))
    end
    local box1 = LuaCCSprite:createWithSpriteFrameName("ac_bsmz_box1.png",showRd1)
    box1:setTouchPriority(-(self.layerNum-1)*20-5)
    box1:setAnchorPoint(ccp(0.5,0.5))
    box1:setPosition(ccp(rw1*0.5,rh1*0.6))
    rankBkg1:addChild(box1)

    local lbBkg1 = CCSprite:createWithSpriteFrameName("ac_bsmz_lb_bkg.png")
    lbBkg1:setAnchorPoint(ccp(0.5,1))
    lbBkg1:setPosition(ccp(rw1*0.5,box1:getPositionY()-box1:getContentSize().height*0.5))
    rankBkg1:addChild(lbBkg1)
    self.lbBkg1=lbBkg1

    local otherAwardLb1=GetTTFLabel(getlocal("ac_bsmz_otherAward"),G_getLS(22,16))
    otherAwardLb1:setAnchorPoint(ccp(0.5, 0.5))
    otherAwardLb1:setPosition(ccp(lbBkg1:getContentSize().width*0.5, lbBkg1:getContentSize().height*0.5))
    lbBkg1:addChild(otherAwardLb1)

    local rdata1=vo.ranklist[1]
    local nameLb1=GetTTFLabel(rdata1 and rdata1[2] or "",G_getLS(22,16))
    nameLb1:setAnchorPoint(ccp(0.5, 1))
    nameLb1:setColor(G_ColorYellowPro)
    nameLb1:setPosition(ccp(lbBkg1:getPositionX(), lbBkg1:getPositionY()-lbBkg1:getContentSize().height))
    rankBkg1:addChild(nameLb1)
    self.nameLb1=nameLb1

    local jstr1=rdata1 and getlocal("ac_bsmz_lb5",{rdata1[3]}) or ""
    local jfLb1=GetTTFLabel(jstr1,G_getLS(22,18))
    jfLb1:setAnchorPoint(ccp(0.5, 1))
    jfLb1:setPosition(ccp(nameLb1:getPositionX(), nameLb1:getPositionY()-nameLb1:getContentSize().height))
    rankBkg1:addChild(jfLb1)
    self.jfLb1=jfLb1

    --rank2
    local rankBkg2 = CCSprite:createWithSpriteFrameName("ladder_top_2.png")
    rankBkg2:setAnchorPoint(ccp(0,1))
    rankBkg2:setPosition(ccp(15,rankBkg1:getPositionY()-20))
    self.bgLayer:addChild(rankBkg2)
    local rw2=rankBkg2:getContentSize().width
    local rh2=rankBkg2:getContentSize().height

    local rankLb2=GetTTFLabel(getlocal("ac_bsmz_rank2"),G_getLS(25,20))
    rankLb2:setAnchorPoint(ccp(0.5, 0.5))
    rankLb2:setPosition(ccp(rw2*0.5, rh2*0.85))
    rankBkg2:addChild(rankLb2)

    local function showRd2()
        G_showReward2(vo.exRank[2],self.layerNum+1,CCSizeMake(600,350),true,getlocal("ac_bsmz_otherAward"))
    end
    local box2 = LuaCCSprite:createWithSpriteFrameName("ac_bsmz_box2.png",showRd2)
    box2:setAnchorPoint(ccp(0.5,0.5))
    box2:setTouchPriority(-(self.layerNum-1)*20-5)
    box2:setPosition(ccp(rw2*0.5,rh2*0.6))
    rankBkg2:addChild(box2)

    local lbBkg2 = CCSprite:createWithSpriteFrameName("ac_bsmz_lb_bkg.png")
    lbBkg2:setAnchorPoint(ccp(0.5,1))
    lbBkg2:setPosition(ccp(rw2*0.5,box2:getPositionY()-box2:getContentSize().height*0.5))
    rankBkg2:addChild(lbBkg2)
    self.lbBkg2=lbBkg2

    local otherAwardLb2=GetTTFLabel(getlocal("ac_bsmz_otherAward"),G_getLS(22,16))
    otherAwardLb2:setAnchorPoint(ccp(0.5, 0.5))
    otherAwardLb2:setPosition(ccp(lbBkg2:getContentSize().width*0.5, lbBkg2:getContentSize().height*0.5))
    lbBkg2:addChild(otherAwardLb2)

    local rdata2=vo.ranklist[2]
    local nameLb2=GetTTFLabel(rdata2 and rdata2[2] or "",G_getLS(22,16))
    nameLb2:setAnchorPoint(ccp(0.5, 1))
    nameLb2:setColor(G_ColorYellowPro)
    nameLb2:setPosition(ccp(lbBkg2:getPositionX(), lbBkg2:getPositionY()-lbBkg2:getContentSize().height))
    rankBkg2:addChild(nameLb2)
    self.nameLb2=nameLb2

    local jstr2=rdata2 and getlocal("ac_bsmz_lb5",{rdata2[3]}) or ""
    local jfLb2=GetTTFLabel(jstr2,G_getLS(22,18))
    jfLb2:setAnchorPoint(ccp(0.5, 1))
    jfLb2:setPosition(ccp(nameLb2:getPositionX(), nameLb2:getPositionY()-nameLb2:getContentSize().height))
    rankBkg2:addChild(jfLb2)
    self.jfLb2=jfLb2

    --rank3
    local rankBkg3 = CCSprite:createWithSpriteFrameName("ladder_top_3.png")
    rankBkg3:setAnchorPoint(ccp(1,1))
    rankBkg3:setPosition(ccp(G_VisibleSizeWidth-15,rankBkg2:getPositionY()-20))
    self.bgLayer:addChild(rankBkg3)
    local rw3=rankBkg3:getContentSize().width
    local rh3=rankBkg3:getContentSize().height

    local rankLb3=GetTTFLabel(getlocal("ac_bsmz_rank3"),G_getLS(25,20))
    rankLb3:setAnchorPoint(ccp(0.5, 0.5))
    rankLb3:setPosition(ccp(rw3*0.5, rh3*0.85))
    rankBkg3:addChild(rankLb3)

    local function showRd3()
        G_showReward2(vo.exRank[3],self.layerNum+1,CCSizeMake(620,350),true,getlocal("ac_bsmz_otherAward"))
    end
    local box3 = LuaCCSprite:createWithSpriteFrameName("ac_bsmz_box3.png",showRd3)
    box3:setAnchorPoint(ccp(0.5,0.5))
    box3:setTouchPriority(-(self.layerNum-1)*20-5)
    box3:setPosition(ccp(rw3*0.5,rh3*0.6))
    rankBkg3:addChild(box3)

    local lbBkg3 = CCSprite:createWithSpriteFrameName("ac_bsmz_lb_bkg.png")
    lbBkg3:setAnchorPoint(ccp(0.5,1))
    lbBkg3:setPosition(ccp(rw3*0.5,box3:getPositionY()-box3:getContentSize().height*0.5+3))
    rankBkg3:addChild(lbBkg3)
    self.lbBkg3=lbBkg3

    local otherAwardLb3=GetTTFLabel(getlocal("ac_bsmz_otherAward"),G_getLS(22,16))
    otherAwardLb3:setAnchorPoint(ccp(0.5, 0.5))
    otherAwardLb3:setPosition(ccp(lbBkg3:getContentSize().width*0.5, lbBkg3:getContentSize().height*0.5))
    lbBkg3:addChild(otherAwardLb3)

    local rdata3=vo.ranklist[3]
    local nameLb3=GetTTFLabel(rdata3 and rdata3[2] or "",G_getLS(22,16))
    nameLb3:setAnchorPoint(ccp(0.5, 1))
    nameLb3:setColor(G_ColorYellowPro)
    nameLb3:setPosition(ccp(lbBkg3:getPositionX(), lbBkg3:getPositionY()-lbBkg3:getContentSize().height))
    rankBkg3:addChild(nameLb3)
    self.nameLb3=nameLb3

    local jstr3=rdata3 and getlocal("ac_bsmz_lb5",{rdata3[3]}) or ""
    local jfLb3=GetTTFLabel(jstr3,G_getLS(22,18))
    jfLb3:setAnchorPoint(ccp(0.5, 1))
    jfLb3:setPosition(ccp(nameLb3:getPositionX(), nameLb3:getPositionY()-nameLb3:getContentSize().height))
    rankBkg3:addChild(jfLb3)
    self.jfLb3=jfLb3

    self.cellLen=SizeOfTable(vo.ranklist or {})
    self.cellLen=math.max(0,self.cellLen-3)
    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,rankBkg3:getPositionY()-rh3-35-15),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,35))--40
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

    self:updateUI()
end

function acBsmzTab2:getRankRewardStr(reawrdCfg)
    local vo=acBsmzVoApi:getAcVo()
    local rewardStr = ""
    for k,v in pairs(vo.section) do
        local str
        local awardStr=""
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(vo.rankReward[k])
        for k,v in pairs(award) do
            local nameStr=v.name
            if k==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v.num
            else
                awardStr = awardStr..nameStr .. " x" .. v.num .. ","
            end
        end
        if rank1 == rank2 then
            str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
        else
            str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
        end
        rewardStr=rewardStr..str.."\n"
    end
    return rewardStr
end

function acBsmzTab2:eventHandler(handler,fn,idx,cel)
    local cellW = G_VisibleSizeWidth-40
    local cellH = 60
    if fn=="numberOfCellsInTableView" then
        return self.cellLen
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW,cellH)-- -100
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo=acBsmzVoApi:getAcVo()
        local bkgW=self.bgLayer:getContentSize().width
        local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function()end)
        smallBkg:setContentSize(CCSizeMake(bkgW-60,cellH-5))
        smallBkg:setAnchorPoint(ccp(0.5,0))
        smallBkg:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,5))
        cell:addChild(smallBkg)

        local fsize=G_getLS(22,16)
        local info=vo.ranklist[idx+4]
        local my=cellH*0.5

        local lb_rank=GetTTFLabel(idx+4,fsize)
        lb_rank:setAnchorPoint(ccp(0, 0.5))
        lb_rank:setPosition(ccp(30, smallBkg:getContentSize().height*0.5))
        smallBkg:addChild(lb_rank)

        local lb_name=GetTTFLabel(info[2],fsize)
        lb_name:setAnchorPoint(ccp(0, 0.5))
        lb_name:setPosition(ccp(120, lb_rank:getPositionY()))
        smallBkg:addChild(lb_name)

        local lb_jifen=GetTTFLabel(getlocal("ac_bsmz_lb5",{info[3]}),fsize)
        lb_jifen:setAnchorPoint(ccp(0, 0.5))
        lb_jifen:setPosition(ccp(350, lb_rank:getPositionY()))
        smallBkg:addChild(lb_jifen)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
        elseif fn=="ccTouchEnded"  then
    end
end

function acBsmzTab2:updateUI()
    local vo = acBsmzVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
          
        else
            if self.tv then
              self.cellLen=SizeOfTable(vo.ranklist or {})
              self.cellLen=math.max(0,self.cellLen-3)
              -- local recordPoint=self.tv:getRecordPoint()
              self.tv:reloadData()
              -- self.tv:recoverToRecordPoint(recordPoint)
            end

            local isStop=acBsmzVoApi:acIsStop()
            local curRank=vo.currank
            local canDraw=curRank<=vo.section[#vo.section][2] and curRank>0
            if isStop==true and vo.isDraw==0 and canDraw==true then
                self.rewardBtn:setEnabled(true)
            else
                self.rewardBtn:setEnabled(false)
            end

            if self.myNumLb then
                self.myNumLb:setString(getlocal("ac_bsmz_lb5",{vo.jf}))
                local myRank=vo.currank
                local rankStr= (myRank and myRank>0) and myRank or getlocal("dimensionalWar_out_of_rank")
                self.myRankLb:setString(getlocal("ac_Hfdz_task_tab2_lb8",{rankStr}))

                for ii=1,3 do
                    if vo and vo.ranklist and vo.ranklist[ii] and vo.ranklist[ii][3]>=vo.extraLimit then
                        self["lbBkg"..ii]:setVisible(true)
                    else
                        self["lbBkg"..ii]:setVisible(false)
                    end

                    local rdata=vo.ranklist[ii]
                    self["nameLb"..ii]:setString(rdata and rdata[2] or "")
                    local jstr=rdata and getlocal("ac_bsmz_lb5",{rdata[3]}) or ""
                    self["jfLb"..ii]:setString(jstr)
                    self["jfLb"..ii]:setPosition(ccp(self["nameLb"..ii]:getPositionX(), self["nameLb"..ii]:getPositionY()-self["nameLb"..ii]:getContentSize().height))
                end
            end
        end
    end
end

function acBsmzTab2:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
end
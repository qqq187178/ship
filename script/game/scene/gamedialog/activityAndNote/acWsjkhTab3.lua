acWsjkhTab3=commonDialog:new()

function acWsjkhTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

	return nc
end	

function acWsjkhTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acWsjkhTab3:initTableView()
    local infoBkg = G_addSp_noPlist(self.bgLayer, "public/acWsjkh/acWsjkh_tab3Banner.png", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    local vo=acWsjkhVoApi:getAcVo()

    local descBg = G_addScale9Sp(infoBkg, ccp(G_getW(infoBkg)-10, G_getH(infoBkg)-110), "acWsjkh_blackBg.png", CCRect(46,12,1,1), CCSizeMake(395, 100), {anchorCcp=ccp(1, 1), chilNum=1})
    local str11="ac_wsjkh_tab3_desc"
    if vo.appear and vo.appear==2 then
        str11="ac_wsjkh2_tab3_desc"
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_getW(descBg)-20, G_getH(descBg)-20),getlocal(str11),G_getLS(20, 18),kCCTextAlignmentLeft)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(10,10))
    descBg:addChild(desTv)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)

    local acVo = acWsjkhVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acWsjkhVoApi:getStartTime(),acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("ac_wsjkh_time_lb3").." "..timeStr,G_getLS(20, 18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_getW(infoBkg)*0.5, G_getH(infoBkg)-90))
    infoBkg:addChild(messageLabel)

    local function infoFun()
        local infoSize=25
        if G_isLongLanguage() then
            infoSize=20
        end
        local td=smallDialog:new()
        local tabStr = nil 
        local rewardTip = self:getRankRewardStr(v)
        print(rewardTip)
        tabStr ={"\n",getlocal("ac_wsjkh_tab3_info4"),getlocal("ac_wsjkh_tab3_info3"),getlocal("ac_wsjkh_tab3_info2"),getlocal("ac_wsjkh_tab3_info1"),"\n",getlocal("shuoming")}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,infoSize,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoFun,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 0.5))
    menuItemDesc:setScale(1)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
    menuDesc:setPosition(ccp(infoBkg:getContentSize().width-20,messageLabel:getPositionY()))
    infoBkg:addChild(menuDesc)

    local tvY = 110
    local tvH = G_VisibleSize.height-80-G_getH(infoBkg)-45-tvY
    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvH),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))--40
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

    local rankData = acVo.tabInfoTb or {}
    local noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY+tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_subTitleColor})
    noDataLb:setVisible(#rankData <= 0)
    self.noDataLb = noDataLb

    local mx = 30
    local my = G_VisibleSize.height-80-G_getH(infoBkg)-10
    local lb_rank=GetTTFLabel(getlocal("rank"),20)
    lb_rank:setAnchorPoint(ccp(0.5, 1))
    lb_rank:setPosition(ccp(30+mx, my))
    lb_rank:setColor(G_subTitleColor)
    self.bgLayer:addChild(lb_rank, 2)

    local lb_name=GetTTFLabel(getlocal("ac_wsjkh_tab3_lb1"),20)
    lb_name:setAnchorPoint(ccp(0.5, 1))
    lb_name:setPosition(ccp(210+mx, my))
    lb_name:setColor(G_subTitleColor)
    self.bgLayer:addChild(lb_name, 2)

    local lb_people=GetTTFLabel(getlocal("ac_wsjkh_tab3_lb2"),20)
    lb_people:setAnchorPoint(ccp(0.5, 1))
    lb_people:setPosition(ccp(380+mx, my))
    lb_people:setColor(G_subTitleColor)
    self.bgLayer:addChild(lb_people, 2)

    local lb_jifen=GetTTFLabel(getlocal("ac_wsjkh_tab3_lb3"),20)
    lb_jifen:setAnchorPoint(ccp(0.5, 1))
    lb_jifen:setPosition(ccp(500+mx, my))
    lb_jifen:setColor(G_subTitleColor)
    self.bgLayer:addChild(lb_jifen, 2)

    local function rewardHandler( )
        local function getRankCallBack( fn,data )
            local ret,sData=base:checkServerData(data)
            if ret ==true then
                acWsjkhVoApi:updata(sData.data.wsjkh) 
                FormatItem2(sData.data.reward,true,true)
                self:updateUI()
            end
        end
        local vo=acWsjkhVoApi:getAcVo()
        socketHelper:wsjkh_rankReward(vo.currank,getRankCallBack)--rank 排名
    end 

    self.rewardBtn = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardHandler,nil,getlocal("newGiftsReward"),25,11)
    self.rewardBtn:setAnchorPoint(ccp(0.5,0))
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(rewardMenu,2)
    self.rewardBtn:setEnabled(false)

    local titleBg = G_addScale9Sp(self.bgLayer, ccp(0, lb_jifen:getPositionY()-G_getH(lb_jifen)/2), "newUI_bkg6.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 50), {anchorCcp=ccp(0,0.5), childNum=1} )
    -- 排行榜按钮
    local function rankRHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        require "luascript/script/game/scene/gamedialog/activityAndNote/acWsjkhRewardSD"
        local td = acWsjkhRewardSD:new()
        local titleStr = getlocal("ac_sykt_jlyl")
        local rInfo = self:getRInfo()
        local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 540, height = 595, dataTb={rInfo=rInfo}, noTouch=true}
        td:init(params)

    end
    local rankRBtn = G_addBtn(infoBkg, self.layerNum, ccp(G_getW(infoBkg)-10, G_getH(infoBkg)-230), "", "adj_icon_rank.png", "adj_icon_rank.png", rankRHandler, {anchorCcp=ccp(1,0.5)})

    self:updateUI()
end

function acWsjkhTab3:eventHandler( handler,fn,idx,cel )
    local vo=acWsjkhVoApi:getAcVo()
    local cellW = G_VisibleSizeWidth
    local cellH = 50
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(vo.tabInfoTb or {})
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW,cellH)-- -100
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bkgW=self.bgLayer:getContentSize().width
        local smallBkg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(14, 14, 1, 1),function()end)
        smallBkg:setContentSize(CCSizeMake(G_SW,cellH))
        smallBkg:setAnchorPoint(ccp(0.5, 1))
        smallBkg:setPosition(ccp(self.bgLayer:getContentSize().width*0.5, cellH))
        smallBkg:setOpacity(180)
        cell:addChild(smallBkg)

        if idx%2 ~= 0 then
            smallBkg:setOpacity(255)
        else
            smallBkg:setOpacity(0)
        end

        local fsize=20
        local info=vo.tabInfoTb[idx+1]
        local my=cellH*0.5
        if G_isLongLanguage() then
            fsize=14
        end
        local mx = 30

        local lb_rank=GetTTFLabel(idx+1,fsize)
        lb_rank:setAnchorPoint(ccp(0.5, 0.5))
        lb_rank:setPosition(ccp(30+mx, my))
        smallBkg:addChild(lb_rank)

        local imgScale=0.35
        local imgStr="icon_alliance_gem.png"
        local paramTb=info[5] or {}
        if info[5] and SizeOfTable(info[5])<1 then
            paramTb = allianceFlagVoApi:getDefaultFlag(info[2])
        end
        local ibgIcon,iconSp2 = allianceFlagVoApi:getFlagOnWorldScene(paramTb[1],paramTb[2],paramTb[3],paramTb[4])
        ibgIcon:setScale(0.15)
        ibgIcon:setAnchorPoint(ccp(0.5, 0.5))
        ibgIcon:setPosition(ccp(lb_rank:getPositionX()+35, my-5))
        smallBkg:addChild(ibgIcon)
        ibgIcon:addChild(iconSp2)
        iconSp2:setAnchorPoint(ccp(0.5,0.5))
        iconSp2:setPosition(ccp(ibgIcon:getContentSize().width*0.5,ibgIcon:getContentSize().height*0.5))

        local lb_name=GetTTFLabel(info[2],fsize)
        lb_name:setAnchorPoint(ccp(0.5, 0.5))
        lb_name:setPosition(ccp(210+mx, my))
        smallBkg:addChild(lb_name)

        local lb_people=GetTTFLabel(info[4],fsize)
        lb_people:setAnchorPoint(ccp(0.5, 0.5))
        lb_people:setPosition(ccp(380+mx, my))
        smallBkg:addChild(lb_people)

        local lb_jifen=GetTTFLabel(info[3],fsize)
        lb_jifen:setAnchorPoint(ccp(0.5, 0.5))
        lb_jifen:setPosition(ccp(500+mx, my))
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

function acWsjkhTab3:updateUI()
    if self.tv then
        self.tv:reloadData()

        local vo=acWsjkhVoApi:getAcVo()
        local canRank=vo.section[SizeOfTable(vo.section)][2]
        local isNewJoin=false
        if allianceVoApi:getJoinTime()>(acWsjkhVoApi:getStartTime()) then
            isNewJoin=true
        end
        -- print(isNewJoin,allianceVoApi:getJoinTime(),acWsjkhVoApi:getStartTime())
        if base.serverTime>(acWsjkhVoApi:getStartTime()) and vo.currank>0 and vo.currank<=canRank and vo.rk==0 and isNewJoin==false then
            -- print(".........true")
            self.rewardBtn:setEnabled(true)
        else
            -- print(".........false")
            self.rewardBtn:setEnabled(false)
        end

        if self.noDataLb and G_isNull(self.noDataLb) == false then
            local rankInfo = vo.tabInfoTb or {}
            self.noDataLb:setVisible(#rankInfo <= 0 )
        end
    end
end

function acWsjkhTab3:getRankRewardStr(reawrdCfg)
    local vo=acWsjkhVoApi:getAcVo()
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

function acWsjkhTab3:getRInfo()
    local rInfoTb = {}
    local vo=acWsjkhVoApi:getAcVo()
    for k,v in pairs(vo.section) do
        local rank1
        local rank2
        if v[1] and v[2]  then
            rank1 = v[1]
            rank2 = v[2]
        end
        local award = FormatItem(vo.rankReward[k], nil, true)
        local str = ""
        if rank1 == rank2 then
            str = getlocal("ac_qcbs_phjl1",{rank1})
        else
            str = getlocal("ac_qcbs_phjl2",{rank1,rank2})
        end

        table.insert(rInfoTb, {title=str, rd=award})
    end
    return rInfoTb
end

function acWsjkhTab3:dispose()
    G_rj("public/acWsjkh/acWsjkh_tab2Banner.png")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end


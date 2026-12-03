acWnxpJJTab1={}

function acWnxpJJTab1:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    self.jjbjArr = {}
	return nc
end	

function acWnxpJJTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initTableView()
    return self.bgLayer
end

function acWnxpJJTab1:initTableView()
    self.vo = acWnxpVoApi:getAcVo()
    self.appear = self.vo.appear

    local bgPic = "public/acWnxpJJ/ac_wnxp_jj_bg.jpg"
    if self.appear >= 10 then
        bgPic = "public/acWnxpJJ/ac_wnxp_jj_bg_v"..self.appear..".jpg"
    end
    local xxBkg =CCSprite:create(bgPic)

    xxBkg:setAnchorPoint(ccp(0,1))
    xxBkg:setPosition(0,G_SH- 79)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg

    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,18))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 164))
    self.bgLayer:addChild(timeTips,6)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et)
    local messageLabel=GetTTFLabel(timeStr,G_getLS(20,18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2,G_getPy(timeTips) - 20))
    self.bgLayer:addChild(messageLabel,6)

    local tb = {paramTb = {}, anchorCcp = ccp(1, 0.5),childNum = 6}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH-172), 4, "ac_wnxp_info_v9_",tb)

    local MH = 1136
    local jjIconPic = "ac_hzky_jj_jj.png"
    local jjPos = ccp(314,G_SH - 642)
    if self.appear >= 10 then
        jjIconPic = "ac_hzky_jj_jj_v"..self.appear..".png"
        jjPos = ccp(314,G_SH - 607)
        if self.appear == 11 then
            jjPos = ccp(340, G_SH - 595)
        elseif self.appear == 12 then
            jjPos = ccp(322.5, G_SH-(MH-593))
        elseif self.appear == 13 then
            jjPos = ccp(320, G_SH - 610)
        end
    end
    local jjIcon = G_addSp(self.bgLayer,jjPos,jjIconPic,{anchorCcp = ccp(0.5,0.5)})

    --1 头 2身体 3肩膀 4手 5腿 rpos 奖励背景框的位置 rimg 奖励背景框的图片
    local bjPosArr = {
        {rnpos = {-80,1.1},tpos = {-74,52.7},rpos = {200,G_SH - (MH - 764)},pos = {335.6,G_SH - (MH - 734)},img = "ac_hzky_jj_head.png",rimg = "ac_hzky_jj_l1.png"},    --头
        {rnpos = {92.3,14.7},tpos = {93,66},rpos = {487,G_SH - (MH - 737)},pos = {334.6,G_SH - (MH - 620)},img = "ac_hzky_jj_body.png",rimg = "ac_hzky_jj_l2.png"},   --身体
        {rnpos = {-40,2.4},tpos = {-38.5,53.5},rpos = {121,G_SH - (MH - 635)},pos = {342,G_SH - (MH - 684.5)},img = "ac_hzky_jj_jb.png",rimg = "ac_hzky_jj_l3.png"},     --肩膀
        {rnpos = {39.2,1.1},tpos = {40.5,50},rpos = {541.8,G_SH - (MH - 608.6)},pos = {313.5,G_SH - (MH - 549)},img = "ac_hzky_jj_hand.png",rimg = "ac_hzky_jj_l4.png"},   --手
        {rnpos = {-50,1.1},tpos = {-48,52},rpos = {153.5,G_SH - (MH - 331.5)},pos = {326.8,G_SH - (MH - 397)},img = "ac_hzky_jj_leg.png",rimg = "ac_hzky_jj_l5.png"},    --腿
    }
    if self.appear == 10 then
        bjPosArr = {
            {rnpos = {-82,1.1},tpos = {-74,52.7},rpos = {202,G_SH - (MH - 762.5)},pos = {328.6,G_SH - (MH - 732)},img = "ac_hzky_jj_pos1_v10.png",rimg = "ac_hzky_jj_l1.png"},    --头
            {rnpos = {92.3,14.7},tpos = {93,66},rpos = {487.5,G_SH - (MH - 737.5)},pos = {321,G_SH - (MH - 589.5)},img = "ac_hzky_jj_pos2_v10.png",rimg = "ac_hzky_jj_l2.png"},   --身体
            {rnpos = {-47,-25},tpos = {-38.5,25.5},rpos = {129.5,G_SH - (MH - 663)},pos = {324,G_SH - (MH - 775.5)},img = "ac_hzky_jj_pos3_v10.png",rimg = "ac_hzky_jj_l3_v10.png"},     --肩膀
            {rnpos = {39.2,1.1},tpos = {40.5,50},rpos = {519,G_SH - (MH - 568.5)},pos = {315.5,G_SH - (MH - 559)},img = "ac_hzky_jj_pos4_v10.png",rimg = "ac_hzky_jj_l4.png"},   --手
            {rnpos = {-50,1.1},tpos = {-48,52},rpos = {218.5,G_SH - (MH - 337.5)},pos = {324,G_SH - (MH - 389)},img = "ac_hzky_jj_pos5_v10.png",rimg = "ac_hzky_jj_l5.png"},    --腿
        }
    elseif self.appear == 11 then
        bjPosArr = {
            {rnpos = {-82,1.1},tpos = {-74,52.7},rpos = {192,G_SH - 374},pos = {312,G_SH - 404},img = "ac_hzky_jj_pos1_v11.png",rimg = "ac_hzky_jj_l1.png"},    --头
            {rnpos = {92.3,14.7},tpos = {93,66},rpos = {482,G_SH - 435},pos = {366,G_SH - 444},img = "ac_hzky_jj_pos2_v11.png",rimg = "ac_hzky_jj_l2.png"},   --身体
            {rnpos = {-47,-25},tpos = {-38.5,25.5},rpos = {112,G_SH - 502},pos = {318,G_SH - 457},img = "ac_hzky_jj_pos3_v11.png",rimg = "ac_hzky_jj_l3_v10.png"},     --肩膀
            {rnpos = {39.2,1.1},tpos = {40.5,50},rpos = {519,G_SH - 568},pos = {271,G_SH - 680},img = "ac_hzky_jj_pos4_v11.png",rimg = "ac_hzky_jj_l4.png"},   --手
            {rnpos = {-50,1.1},tpos = {-48,52},rpos = {310,G_SH - 799},pos = {301,G_SH - 720},img = "ac_hzky_jj_pos5_v11.png",rimg = "ac_hzky_jj_l5.png"},    --腿
        }
    elseif self.appear == 12 then
        bjPosArr = {
            {rnpos = {-70, 41.5},tpos = {-70+8, 41.5+51.5},rpos = {173, G_SH-(MH-727.5)},pos = {282, G_SH-(MH-655.5)},img = "ac_hzky_jj_pos1_v12.png",rimg = "ac_hzky_jj_l1_v12.png"},    --头
            {rnpos = {102, 55.5},tpos = {102, 55.5+51},rpos = {424, G_SH-(MH-708.5)},pos = {316, G_SH-(MH-599.5)},img = "ac_hzky_jj_pos2_v12.png",rimg = "ac_hzky_jj_l2_v12.png"},   --身体
            {rnpos = {-47, -25},tpos = {-47+8.5, -25+50},rpos = {112, G_SH-(MH-523)},pos = {317, G_SH-(MH-656.5)},img = "ac_hzky_jj_pos3_v12.png",rimg = "ac_hzky_jj_l3_v12.png"},     --肩膀
            {rnpos = {53.5, -25.5},tpos = {53.5+1, -25.5+49},rpos = {530, G_SH-(MH-553.5)},pos = {321.5, G_SH-(MH-654)},img = "ac_hzky_jj_pos4_v12.png",rimg = "ac_hzky_jj_l4_v12.png"},   --手
            {rnpos = {50, -12},tpos = {50+2, -12+51},rpos = {367, G_SH-(MH-410)},pos = {306.5, G_SH-(MH-515.5)},img = "ac_hzky_jj_pos5_v12.png",rimg = "ac_hzky_jj_l5_v12.png"},    --腿
        }
    elseif self.appear == 13 then
        bjPosArr = {
            {rnpos = {-82,1.1},tpos = {-74,52.7},rpos = {186,G_SH - (MH - 772.5)},pos = {335,G_SH - (MH - 743)},img = "ac_hzky_jj_pos1_v13.png",rimg = "ac_hzky_jj_l1.png"},    --头
            {rnpos = {92.3,14.7},tpos = {93,66},rpos = {481.5,G_SH - (MH - 701.5)},pos = {342.5,G_SH - (MH - 518.5)},img = "ac_hzky_jj_pos2_v13.png",rimg = "ac_hzky_jj_l2.png"},   --身体
            {rnpos = {53.5, -25.5},tpos = {53.5+1, -25.5+49},rpos = {535.5,G_SH - (MH - 528)},pos = {345.5,G_SH - (MH - 610.5)},img = "ac_hzky_jj_pos3_v13.png",rimg = "ac_hzky_jj_l4_v12.png"},     --肩膀
            {rnpos = {-50,1.1},tpos = {-48,52},rpos = {99,G_SH - (MH - 514.5)},pos = {133,G_SH - (MH - 424)},img = "ac_hzky_jj_pos4_v13.png",rimg = "ac_hzky_jj_l5.png"},   --手
            {rnpos = {39.2,1.1},tpos = {40.5,50},rpos = {502.5,G_SH - (MH - 332.5)},pos = {342,G_SH - (MH - 425.5)},img = "ac_hzky_jj_pos5_v13.png",rimg = "ac_hzky_jj_l4.png"},    --腿
        }
    end

    local function touchfunc(p1,p2,idx)
        self:clickRnode(idx)
    end

    local function touchfunc1(p1,p2,idx)
        self:clickRnode(idx,true)
    end

    for i=1,#bjPosArr do
        local cfg = bjPosArr[i]
        local jjsp = G_addSp(self.bgLayer,ccp(cfg.pos[1],cfg.pos[2]),cfg.img,{layerNum=self.layerNum,tag = i,callFun=touchfunc1,anchorCcp = ccp(0.5,0.5),touchNum = 10 - i, childNum=3})
        local rfloor = G_addSp(self.bgLayer,ccp(cfg.rpos[1],cfg.rpos[2]),cfg.rimg,{anchorCcp = ccp(0.5,0.5), noTouch = true, childNum=5})
        local pro = acWnxpVoApi:getPercentage(i)
        local proLb = G_addLb(rfloor,ccp(cfg.tpos[1] + G_getW(rfloor) / 2,cfg.tpos[2] + G_getH(rfloor) / 2), pro .. "%",G_getLS(20,16),{anchorCcp = ccp(0.5,0.5)})
        local rnode = G_addNode(rfloor,ccp(cfg.rnpos[1] + G_getW(rfloor) / 2,cfg.rnpos[2] + G_getH(rfloor) / 2),{size = CCSizeMake(70,70)})
        local touchSp = G_addSp(rfloor, ccp(cfg.rnpos[1] + G_getW(rfloor) / 2,cfg.rnpos[2] + G_getH(rfloor) / 2), "iconBg_blue.png", {scale = 0.7,tag = i,layerNum=self.layerNum, touchNum= 30 - i, callFun=touchfunc, anchorCcp=ccp(0.5,0.5)})
        touchSp:setOpacity(0)
        self.jjbjArr[i] = {touchSp = touchSp,rnode = rnode,jjsp = jjsp,rfloor = rfloor,proLb = proLb}
    end

    local tipsf = G_addSp(self.bgLayer,ccp(G_SW/ 2,G_SH - 250),"ac_hzky_jj_tipsf.png",{anchorCcp = ccp(0.5,0.5)})
    local taksName = G_addWrapLb(tipsf,ccp(G_getW(tipsf) / 2,G_getH(tipsf) / 2),getlocal("ac_wnxp_tip_v"..self.appear,{100}),G_getLS(22,18),485,{anchorCcp = ccp(0.5,0.5),lbType = "center"})
    self.proLb = G_addWrapLb(jjIcon,ccp(G_getW(jjIcon) / 2, - 110),"",G_getLS(22,18),G_SW,{anchorCcp = ccp(0.5,0.5),lbType = "center"})
    self:createReward()
end

function acWnxpJJTab1:updateUI()
    local progressValue = 0
    local turn = acWnxpVoApi:getCurTurn()
    if self.vo.progress > 0 then
        local pro = self.vo.progress
        local turnCfg = self.vo.acCfg.giftList[turn]
        local cfg = turnCfg[SizeOfTable(turnCfg)]
        local maxScoreNeed = cfg.scoreNeed
        if turn >= 2 then
            pro = pro - self.vo.acCfg.denominator
            maxScoreNeed = maxScoreNeed - self.vo.acCfg.denominator
        end
        progressValue = math.floor((pro / self.vo.acCfg.denominator) * 100)
        self.proLb:setString(getlocal("ac_wnxp_progress_v9",{[1] = progressValue,[2] = pro,[3] = maxScoreNeed}))
    else
        self.proLb:setString(getlocal("ac_wnxp_progress_v5",{progressValue}))
    end
    self:showAni()
end

function acWnxpJJTab1:showAni()
    for key, value in pairs(self.jjbjArr) do
        local state = acWnxpVoApi:getProRewardState(key)
        value.jjsp:stopAllActions()
        value.jjsp:setOpacity(255)
        value.jjsp:setVisible(state ~= 3)
    end

    local able,minIndex = acWnxpVoApi:getMinOkIndex()
    if able then
        local value = self.jjbjArr[minIndex]
        local fade1 = CCFadeTo:create(0.5,100)
        local fade2 = CCFadeTo:create(0.5,255)
        value.jjsp:runAction(CCRepeatForever:create(G_getActionSequence({fade1,fade2})))
    end
end

function acWnxpJJTab1:createReward()
    local turn = acWnxpVoApi:getCurTurn()
    for key, value in pairs(self.jjbjArr) do
        local rnode = value.rnode
        if rnode then
            rnode:removeAllChildrenWithCleanup(true)
            local rd=FormatItem(self.vo.acCfg.giftList[turn][key].r,nil,true)
            local rewardIcon = G_getItemIcon(rd[1],70,true,self.layerNum)
            -- rewardIcon:setTouchPriority(-(self.layerNum-1)*20-20)
            rewardIcon:setAnchorPoint(ccp(0.5,0.5))
            rewardIcon:setPosition(G_getW(rnode) / 2,G_getH(rnode) / 2)
            rnode:addChild(rewardIcon)
            local state = acWnxpVoApi:getProRewardState(key)
            value.jjsp:setVisible(state ~= 3)
        end
    end
end

function acWnxpJJTab1:clickRnode(idx,able)
    local turn = acWnxpVoApi:getCurTurn()
    local rd=FormatItem(self.vo.acCfg.giftList[turn][idx].r,nil,true)
    local function showPop()
        local btnStr=getlocal("ok")
        local function callback()
        end
        require "luascript/script/game/scene/gamedialog/rewardSmallDialog"
        local td=rewardSmallDialog:new()
        td:init(getlocal("ac_wnxp_progress_reward_v9"),rd,btnStr,self.layerNum+2,callback)
    end

    local cellCfg = self.vo.acCfg.giftList[turn][idx]
    local state = acWnxpVoApi:getProRewardState(idx)
    local function getHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.wnxp then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acWnxpVoApi:updateData(sData.data.wnxp)
                    if sData.data.wnxp.reward then
                        local reward=FormatItem(sData.data.wnxp.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                        end
                        G_showRewardTip(reward,true)
                    end
                    acWnxpVoApi:daDian("p_"..turn.."_"..idx,1)
                    if sData.data.wnxp.sget and sData.data.wnxp.sget > 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wnxp_task_getSuccessTip_v2",{sData.data.wnxp.sget}),28)
                    end
                    local turn1 = acWnxpVoApi:getCurTurn()
                    if turn1 > turn then
                        self:createReward()
                    end
                    self:updateUI()
                end
            end
        end
    end
    if able then
        if state == 2 then
            socketHelper:wnxp_getReward(2,idx,turn,nil,getHandler)
        end
        return 
    end
    if state == 1 then
        showPop()
    elseif state == 2 then
        socketHelper:wnxp_getReward(2,idx,turn,nil,getHandler)
    elseif state == 3 then
        showPop()
    end
end

function acWnxpJJTab1:dispose()
    G_rj("public/acWnxpJJ/ac_wnxp_jj_bg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

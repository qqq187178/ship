acXrdzDialog = commonDialog:new()

function acXrdzDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acXrdz/acXrdz")
    G_ap("public/acXrdz/acXrdz2")
    G_ap("public/acGroupImages/acGroup_GE2022")
    return nc
end

function acXrdzDialog:initTableView()
    G_addSp_noPlist(self.bgLayer,"public/acXrdz/acXrdz_bkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})
    local snowManEff = function()
        local nilFunc = function()
            do return end
        end
        self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=nilFunc,layerNum=self.layerNum+1,touchNum=10})
        print("点击雪人特效")
        local sc1 = CCScaleTo:create(0.2,0.95,0.95)
        local sc2 = CCScaleTo:create(0.3,1.05,1.05)
        local sc3 = CCScaleTo:create(0.5,1,1)
        local acArr = CCArray:create()
        acArr:addObject(sc1)
        acArr:addObject(sc2)
        acArr:addObject(sc3)
        local seq = CCSequence:create(acArr)
        self.bigSnowMan:runAction(seq)
        local endeff = function()
            self.animLayer:removeFromParentAndCleanup(true)
        end
        G_addOneEff(self.bgLayer,ccp(0,0),10,"ac_xrdz_snow2_",{anchorCcp=ccp(0,0),isOne=true,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE},callBack=endeff})
    end
    self.bigSnowMan = G_addSp(self.bgLayer,ccp(G_SW/2,G_SH/2),"ac_xrdz_bigSnowMan.png",{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,callFun=snowManEff,touchNum=8})
    G_addOneEff(self.bgLayer,ccp(0,0),10,"ac_xrdz_snow1_",{anchorCcp=ccp(0,0),scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.panelLineBg:setVisible(false) 

    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xrdz then
            acXrdzVoApi:updateData(sData.data.xrdz)
            self:initTitle()
            if sData.data.xrdz.memlist then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzBattleDialog"
                local event = 0
                local report = nil
                if sData.data.xrdz.eventType then
                    event = sData.data.xrdz.eventType
                end
                if sData.data.xrdz.report then
                    report = sData.data.xrdz.report
                end
                local openDialog=acXrdzBattleDialog:new(sData.data.xrdz.memlist,event,report,self)
                local sd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("activity_xrdz_title"), true, self.layerNum+1)
                sceneGame:addChild(sd,self.layerNum+1) 
            end
        end
    end
    socketHelper:xrdz_refresh(callback)
end

function acXrdzDialog:initTitle()
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    -- local timeStr = activityVoApi:getActivityTimeStr(0,222222222)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-100),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,0.5)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-120),timeStr,20,{anchorCcp=ccp(0.5,0.5)})

    local needScore = 0
    for i=1,cfg.rankNeed-1,1 do
        needScore = needScore + cfg.levelList[i].upNeed
    end

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 6, "ac_xrdz_info",{anchorCcp=ccp(0.5,0.5),paramTb={nil,nil,nil,nil,nil,{needScore}}})

    G_addScale9Sp(self.bgLayer,ccp(320,330),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(140,30),{anchorCcp=ccp(0.5,0.5),opacity=200})
    G_addItem(self.bgLayer,self.layerNum,ccp(260,330),50,FormatItem(cfg.ticketProp)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})

    self.p1NumLb = G_addLb(self.bgLayer,ccp(320,330),vo and vo.p1 or 0,20,{anchorCcp=ccp(0.5,0.5)})

    local getway = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
        local td = acFhjtbGetDiceSD:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_nqct_lb9"), width = 540, height = 730, dataTb={wayTb=cfg.from, noTouch=true}}
        td:init(params)
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(380,330),"","newUI_plusBtn.png","newUI_plusBtn.png",getway,{anchorCcp=ccp(0.5,0.5)})

    local prize = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzPrizeDialog"
        local openDialog=acXrdzPrizeDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540,700),self)
        sceneGame:addChild(sd,self.layerNum+1) 
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(50,400),"","ac_xrdz_reward.png","ac_xrdz_reward.png",prize,{anchorCcp=ccp(0.5,0.5)})
    self.redPoint = G_addOneEff(self.bgLayer,ccp(50,400),10,"ac_xrdz_rewardEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
    if vo.p2 == nil or vo.p2 == 0 then
        self.redPoint:setVisible(false)
    end

    local setForm = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzSetTankDialog"
        local openDialog=acXrdzSetTankDialog:new()
        local sd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("ac_yjxd_rank_troops"), true, self.layerNum+1)
        sceneGame:addChild(sd,self.layerNum+1) 
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(50,300),"","ac_xrdz_form.png","ac_xrdz_form.png",setForm,{anchorCcp=ccp(0.5,0.5)})

    self.startPp = false

    local pipei = function()
        if vo.p1 < cfg.ticketCost then
            G_showTipsDialog(getlocal("backstage30055"))
            do return end
        end
        if acXrdzVoApi:setedTroops() == false then
            G_showTipsDialog(getlocal("ac_xrdz_qxszzr"))
        end
        self.startPp = true
        local nilFunc = function()
            do return end
        end
        self.p1NumLb:setString(vo.p1 - cfg.ticketCost)
        self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=100,callFun=nilFunc,layerNum=self.layerNum+1,touchNum=10})
        local cancel = function()
            self.startPp = false
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.xrdz then
                    acXrdzVoApi:updateData(sData.data.xrdz)
                    self.p1NumLb:setString(vo.p1)
                    self.animLayer:removeFromParentAndCleanup(true)
                end
            end
            socketHelper:xrdz_cancel(cb)
        end
        G_addSp(self.animLayer,ccp(320,G_SH-404),"ac_xrdz_ppBg.png",{anchorCcp=ccp(0.5,0.5)})
        local circle = G_addSp(self.animLayer,ccp(320,G_SH-433),"ac_xrdz_ppCircle.png",{anchorCcp=ccp(0.5,0.5)})
        local round = CCRotateBy:create(1,360)
        circle:runAction(CCRepeatForever:create(round))
        local glow = G_addSp(self.animLayer,ccp(0,0),"ac_xrdz_ppGlow.png",{anchorCcp=ccp(0,0)})
        glow:setOpacity(51)
        local fade1 = CCFadeTo:create(0.5,255)
        local fade2 = CCFadeTo:create(0.5,51)
        local fadeSeq = CCSequence:createWithTwoActions(fade1,fade2)
        glow:runAction(CCRepeatForever:create(fadeSeq))
        G_addOneEff(self.animLayer,ccp(0,0),10,"ac_xrdz_ppEff",{anchorCcp=ccp(0,0),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        self.memberNumLb = G_addLb(self.animLayer,ccp(320,G_SH-433),getlocal("ac_xrdz_zzpp",{1,4}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        G_addBtn(self.animLayer,self.layerNum+1,ccp(320,300),getlocal("ac_xrdz_qxpp"),"newUI_btn4.png","newUI_btn4.png",cancel,{anchorCcp=ccp(0.5,0.5),touchNum=12})
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(320,220),getlocal("ac_xrdz_kspp"),"newUI_btn8.png","newUI_btn8.png",pipei,{anchorCcp=ccp(0.5,0.5)})

    G_addItem(self.bgLayer,self.layerNum,ccp(300,160),50,FormatItem(cfg.ticketProp)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    G_addLb(self.bgLayer,ccp(330,160),"x"..cfg.ticketCost,G_getLS(20,16),{anchorCcp=ccp(0,0.5),fColor=G_ColorBlack})

    local phb = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.xrdz then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzRankDialog"
                local openDialog=acXrdzRankDialog:new()
                local sd = openDialog:init(self.layerNum+1,CCSizeMake(540,800),self,sData.data.xrdz.list[1],sData.data.xrdz.list[2],sData.data.xrdz.other)
                sceneGame:addChild(sd,self.layerNum+1) 
            end
        end
        socketHelper:xrdz_rank(cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(590,400),"","ac_xrdz_rank.png","ac_xrdz_rank.png",phb,{anchorCcp=ccp(0.5,0.5)})

    local record = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.xrdz then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzRecordDialog"
                local openDialog=acXrdzRecordDialog:new(sData.data.xrdz.report)
                local sd = openDialog:init(self.layerNum+1, CCSizeMake(540,700),self)
                sceneGame:addChild(sd,self.layerNum+1) 
            end
        end
        socketHelper:xrdz_record(cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(590,300),"","ac_xrdz_log.png","ac_xrdz_log.png",record,{anchorCcp=ccp(0.5,0.5)})

end

function acXrdzDialog:tick()
    if self.startPp == true then
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.xrdz then
                acXrdzVoApi:updateData(sData.data.xrdz)
                if sData.data.xrdz.memnum and self.memberNumLb then
                    self.memberNumLb:setString(getlocal("ac_xrdz_zzpp",{sData.data.xrdz.memnum,4}))
                end
                if sData.data.xrdz.full == true then
                    self.startPp = false
                    if self.animLayer then
                        self.animLayer:removeFromParentAndCleanup(true)
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzBattleDialog"
                        local openDialog=acXrdzBattleDialog:new(sData.data.xrdz.memlist,nil,nil,self)
                        local sd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("activity_xrdz_title"), true, self.layerNum+1)
                        sceneGame:addChild(sd,self.layerNum+1) 
                    end
                end
            end
        end
        socketHelper:xrdz_apply(cb)
    end
end

function acXrdzDialog:dispose()
    if self.startPp == true then
        self.startPp = false
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.xrdz then
                
            end
        end
        socketHelper:xrdz_cancel(cb)
    end
    G_rp("public/acXrdz/acXrdz")
    G_rp("public/acXrdz/acXrdz2")
    G_rp("public/acGroupImages/acGroup_GE2022")
end
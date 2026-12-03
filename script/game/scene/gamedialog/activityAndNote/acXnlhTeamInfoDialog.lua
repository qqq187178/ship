acXnlhTeamInfoDialog = smallDialog:new()

function acXnlhTeamInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acXnlh/acXnlh")
    return nc
end

function acXnlhTeamInfoDialog:init(layerNum, dialogSize, acDialog, teamInfo, invited)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.teamInfo = teamInfo
    self.invited = invited
    
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xnlh_lhxq"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local nilcb = function()
        do return end
    end
    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-50),"ac_xnlh_banner1.png",{anchorCcp=ccp(0.5,1),childNum=0,touchNum=4,callFun=nilcb})

    G_addSp(self.bgLayer,ccp(130,580),"ac_xnlh_box"..self.teamInfo.boxid..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.73})

    -- local ret = function()
    --     self:close()
    -- end
    -- G_addBtn(self.bgLayer,self.layerNum,ccp(40,670),"","ac_xnlh_return.png","ac_xnlh_return.png",ret,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    local posTb = {
        ccp(280,650),
        ccp(350,650),
        ccp(420,650),
        ccp(490,650),
        ccp(280,570),
        ccp(350,570),
        ccp(420,570),
        ccp(490,570),
    }

    local team = self.teamInfo
    local boxidx = team.boxid
    local boxcfg = cfg.numrewardList[boxidx]

    local gifts = FormatItem(boxcfg.r,nil,true)
    local mygift = team.leaderReward
    local gifts1 = {}
    for k,v in pairs(gifts) do
        v.num = v.num * (mygift[k] or 0)
        if v.num > 0 then
            table.insert(gifts1,v)
        end
    end
    for k,v in pairs(gifts1) do
        G_addItem(self.bgLayer,self.layerNum,posTb[k],60,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end
    G_addLb(self.bgLayer,ccp(380,500),getlocal("ac_xnlh_mySelect"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addScale9Sp(self.bgLayer,ccp(270,290),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,320),{anchorCcp=ccp(0.5,0.5),childNum=0,noTouch=true})

    G_addSp(self.bgLayer,ccp(270,450),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(270,450),getlocal("ac_xnlh_memNum",{#team.memList,5}),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})

    local xq = function()
        self:toggleReward()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(490,420),"","ac_xnlh_fdj.png","ac_xnlh_fdj.png",xq,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    local callfun3 = function(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local callfun4 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv1 = G_addTv(self.bgLayer,ccp(10,140),self.layerNum+1,CCSizeMake(520,270),callfun3,callfun4,120,#team.memList,{anchorCcp=ccp(0,0),noBound=true})

    G_addWrapLb(self.bgLayer,ccp(270,100),getlocal("ac_xnlh_yqDesc2"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(227,139,105)})

    local cb = function()
        --从聊天邀请过来的
        if self.invited == true then
            if acXnlhVoApi:isMyTeam(self.teamInfo) then
                G_showTipsDialog(getlocal("ac_xnlh_cantjoinmyteam"))
                do return end
            end
            local acTitle="ac_xnlh_lhjs"
            require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhShopDialog")
            local openDialog=acXnlhShopDialog:new(nil,self.teamInfo.teamid)
            local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, self.layerNum+1);
            sceneGame:addChild(vd,self.layerNum+1)
            self:close()
            do return end
        end
        if acXnlhVoApi:teamFulled(self.teamInfo.boxid) >= 4 then
            G_showTipsDialog(getlocal("ac_xnlh_teamLimit"))
            do return end
        end
        local myteams = acXnlhVoApi:getMyTeams()
        local bagFlag = 1--1未拥有，2拥有且只有1人，3拥有且有多人
        for k,v in pairs(myteams) do
            G_dayin(v)
            if v.boxid == team.boxid then
                if #v.memList == 1 then
                    bagFlag = 2
                else
                    bagFlag = 3
                end
            end
        end
        if bagFlag == 1 then
            local cb1 = function()
                require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhDzlpDialog")
                local sd = acXnlhDzlpDialog:new()
                local dialog = sd:init(self.layerNum+1,CCSizeMake(540,750),self.acDialog,team.teamid,team.boxid,nil)
                sceneGame:addChild(dialog,self.layerNum+1)
                self:close()
            end
            local cb2 = function()
                require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhDzlpDialog")
                local sd = acXnlhDzlpDialog:new()
                local dialog = sd:init(self.layerNum+1,CCSizeMake(540,750),self.acDialog,team.teamid,team.boxid,team.leaderReward)
                sceneGame:addChild(dialog,self.layerNum+1)
                self:close()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cb1,getlocal("dialog_title_prompt"),getlocal("ac_xnlh_xzdzfs"),nil,self.layerNum+2,nil,nil,cb2,getlocal("ac_xnlh_zydp"),getlocal("ac_xnlh_fzdz"))
        elseif bagFlag == 2 then
            local cb1 = function()
                local cb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        local acVo = acXnlhVoApi:getAcVo()
                        acVo:updateSpecialData(sData.data.xnlh)
                        require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhMyGiftDialog")
                        local sd = acXnlhMyGiftDialog:new()
                        local team = {}
                        local teamidx = 0
                        if sData.data.xnlh.nl then
                            for k,v in pairs(sData.data.xnlh.nl) do
                                teamidx = k
                                if v[3] == self.teamInfo.teamid then
                                    team.teamid = v[3]
                                    team.boxid = v[8]
                                    team.curNum = v[4]
                                    team.myReward = v[2]
                                    team.leaderReward = v[2]
                                    team.got = v[6]>0 and true or false
                                    team.memList = {}
                                    for k1,v1 in pairs(sData.data.xnlh.mylist) do
                                        if v1[1][1] == team.teamid then
                                            for k2,v2 in pairs(v1) do
                                                local member = {}
                                                member.name = v2[5]
                                                if v2[4] == 0 then
                                                    local names = Split(v2[5],"-")
                                                    member.name = acXnlhVoApi:getRobotName(tonumber(names[1]),tonumber(names[2]),tonumber(names[3]))
                                                end
                                                member.h1 = v2[6]
                                                member.h2 = v2[7]
                                                member.h3 = v2[8]
                                                member.gift = {}
                                                for i=1,v[4]-1,1 do
                                                    local gift = {}
                                                    if v2[10][i] == nil or next(v2[10][i]) == nil then
                                                        gift.open = 0
                                                    else
                                                        gift.open = 1
                                                        gift.r = v2[10][i]
                                                    end
                                                    table.insert(member.gift,gift)
                                                end
                                                table.insert(team.memList,member)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        if self.acDialog and self.acDialog.acDialog and self.acDialog.acDialog.tv then
                            self.acDialog.acDialog.myteams = acXnlhVoApi:getMyTeams()
                            self.acDialog.acDialog.tv:reloadData()
                        end
                        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,750),self.acDialog,teamidx,team)
                        sceneGame:addChild(dialog,self.layerNum+1)
                        self.acDialog:refreshData(false)
                        self:close()
                    end
                end
                socketHelper:xnlh_join(team.teamid,cb)
            end
            local cb2 = function()
                do return end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cb1,getlocal("dialog_title_prompt"),getlocal("ac_xnlh_sfjrdw"),nil,self.layerNum+2,nil,nil,cb2,getlocal("confirm"),getlocal("cancel"))
        elseif bagFlag == 3 then
            G_showTipsDialog(getlocal("ac_xnlh_yydw"))
        end
    end
    local btnStr = getlocal("oceanExpedition_manage_btn_3")
    if self.invited == true then
        btnStr = getlocal("ac_xnlh_jrhd")
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),btnStr,"newUI_btn4.png","newUI_btn4.png",cb,{anchorCcp=ccp(0.5,0.5)})


    self.showXq = false
    self.xqNode = CCNode:create()
    self.xqNode:setPosition(0,0)
    self.bgLayer:addChild(self.xqNode,6)

    return self.dialogLayer
end

function acXnlhTeamInfoDialog:toggleReward()
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    if self.showXq == true then
        self.showXq = false
        self.xqNode:removeAllChildrenWithCleanup(true)
    else
        self.showXq = true
        local nilfunc = function()
            do return end
        end
        G_addScale9Sp(self.xqNode,ccp(315,270),"ac_xnlh_rewardBg.png",CCRect(0,0,0,0),CCSizeMake(350,300),{anchorCcp=ccp(0.5,0.5),opacity=204,touchNum=5,callFun=nilfunc,layerNum=self.layerNum+1})
        local team = self.teamInfo
        local boxidx = team.boxid

        G_addWrapLb(self.xqNode,ccp(315,390),getlocal("ac_xnlh_jlxq"),G_getLS(20,16),300,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        
        local reward = FormatItem(cfg["tp"..boxidx])

        local callfun = function(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH,reward)
        end
        local callfun2 = function(isMoved)
            self.isMoved = isMoved
        end
        self.tv = G_addTv(self.xqNode,ccp(165,130),self.layerNum+1,CCSizeMake(300,240),callfun,callfun2,100,math.ceil(#reward/3),{anchorCcp=ccp(0,0),touchNum=7})
        local nilF = function()
            do return end
        end
        G_addScale9Sp(self.xqNode,ccp(165,130),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(300,150),{anchorCcp=ccp(0,1),touchNum=4,callFun=nilF,opacity=1})
        G_addScale9Sp(self.xqNode,ccp(165,370),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(300,150),{anchorCcp=ccp(0,0),touchNum=4,callFun=nilF,opacity=1})
    end
end

function acXnlhTeamInfoDialog:tvHandler(cell,idx,cellH,reward)
    for i=1,3,1 do
        local index = idx*3+i
        if reward[index] == nil then
            do return end
        end
        G_addItem(cell,self.layerNum+1,ccp(100*i-50,50),80,reward[index],{anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=6})
    end
end

function acXnlhTeamInfoDialog:tvHandler2(cell,idx,cellH)
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    local team = self.teamInfo
    local mems = team.memList
    local member = mems[idx+1]
    local nilFunc = function()
        do return end
    end
    local photoSp = playerVoApi:getPlayerPhotoSpGroup(member.h1,{member.h2,member.h3},"Icon_BG.png",nilFunc)
    photoSp:setPosition(60,60)
    photoSp:setAnchorPoint(ccp(0.5,0.5))
    cell:addChild(photoSp)

    G_addLb(cell,ccp(120,70),member.name,18,{anchorCcp=ccp(0,0.5),fColor=ccc3(101,227,254)})
    local boxidx = team.boxid
    local boxcfg = cfg.numrewardList[boxidx]

    local gifts = FormatItem(boxcfg.r,nil,true)
    for k1,v1 in pairs(member.gift) do
        if v1.open == 0 then
            local cb = function()
                -- if idx+1 == 1 then
                --     G_addItem(cell,self.layerNum,ccp(220+80*k1,60),60,gifts[k1],{anchorCcp=ccp(0.5,0.5),touchNum=4})
                -- end
            end
            G_addSp(cell,ccp(210+65*k1,60),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
            G_addBtn(cell,self.layerNum,ccp(210+65*k1,60),"","ac_xnlh_random.png","ac_xnlh_random.png",cb,{anchorCcp=ccp(0.5,0.5),touchNum=3})
        else
            G_addItem(cell,self.layerNum,ccp(210+65*k1,60),60,FormatItem(v1.r)[1],{anchorCcp=ccp(0.5,0.5)})
        end
    end
    
    G_addScale9Sp(cell,ccp(0,0),"ac_xnlh_line.png",CCRect(0,0,0,0),CCSizeMake(520,2),{anchorCcp=ccp(0,0),noTouch=true})
end

function acXnlhTeamInfoDialog:dispose()
    G_rp("public/acXnlh/acXnlh") 
end
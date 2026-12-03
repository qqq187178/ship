acXnlhDialog = commonDialog:new()

function acXnlhDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acXnlh/acXnlh")
    G_ap("public/acXnlh/acXnlh2")

    return nc;
end

function acXnlhDialog:initTableView()    
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acVo = acXnlhVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.xnlh)
            self:initTitle()
        end
    end
    socketHelper:xnlh_refresh(callback)
end

function acXnlhDialog:initTitle()
    self.panelLineBg:setVisible(false)
    G_addSp(self.bgLayer,ccp(G_SW/2,G_SH-80),"ac_xnlh_banner.png",{anchorCcp=ccp(0.5,1),noTouch=true})
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    -- local timeStr = activityVoApi:getActivityTimeStr(0, 222222222)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-100),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-100), 5, "ac_xnlh_info",{anchorCcp=ccp(0.5,0.5)})

    G_addWrapLb(self.bgLayer,ccp(320,G_SH-150),getlocal("ac_xnlh_dzDesc"),22,500,{anchorCcp=ccp(0.5,1),lbType="center",fColor=ccc3(255,243,145)})

    self.myteams = acXnlhVoApi:getMyTeams()
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local tvH = 800
    if G_isIPad(1,2) == 1 then
        tvH = 630
    end
    self.tv = G_addTv(self.bgLayer,ccp(10,120),self.layerNum,CCSizeMake(620,tvH),callfun,callfun2,340,2,{anchorCcp=ccp(0,0)})

    local boxShop = function()
        print("礼盒集市")
        local acTitle="ac_xnlh_lhjs"
        require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhShopDialog")
        local openDialog=acXnlhShopDialog:new(self)
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, self.layerNum+1);
        sceneGame:addChild(vd,self.layerNum+1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(320,100),getlocal("ac_xnlh_lhjs"),"newUI_btn7.png","newUI_btn7.png",boxShop,{anchorCcp=ccp(0.5,0.5)})
end

function acXnlhDialog:tvHandler(cell,idx,cellH)
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    for i=1,2,1 do
        G_addSp(cell,ccp(300*i-140,cellH/2),"ac_xnlh_boxBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        local index = idx*2+i
        local team = self.myteams[index]
        if team == nil or team.boxid == 0 then
            local dzbz = function()
                require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhDzbzDialog")
                local sd = acXnlhDzbzDialog:new()
                local dialog = sd:init(self.layerNum+1,CCSizeMake(540,720),self,index)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
            G_addBtn(cell,self.layerNum,ccp(300*i-140,cellH/2),"","ac_xnlh_addBox.png","ac_xnlh_addBox.png",dzbz,{anchorCcp=ccp(0.5,0.5)})
            G_addWrapLb(cell,ccp(300*i-140,45),getlocal("ac_xnlh_dzlh"),G_getLS(20,16),280,{anchorCcp=ccp(0.5,0.5),lbType="center"})
        else
            local mybox = function()
                require("luascript/script/game/scene/gamedialog/activityAndNote/acXnlhMyGiftDialog")
                local sd = acXnlhMyGiftDialog:new()
                local dialog = sd:init(self.layerNum+1,CCSizeMake(540,750),self,index,team)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
            G_addWrapLb(cell,ccp(300*i-140,290),getlocal("ac_xnlh_memNum",{#team.memList,cfg.maxpeople}),G_getLS(20,16),280,{anchorCcp=ccp(0.5,0.5),lbType="center"})
            G_addBtn(cell,self.layerNum,ccp(300*i-140,170),"","ac_xnlh_box"..team.boxid..".png","ac_xnlh_box"..team.boxid..".png",mybox,{anchorCcp=ccp(0.5,0.5)})
            
            local showEff = false
            for k1,v1 in pairs(team.memList) do
                if v1.name == playerVoApi:getPlayerName() then
                    local gifts = v1.gift
                    for k2,v2 in pairs(gifts) do
                        if v2.open == 0 then
                            showEff = true
                            break
                        end
                    end
                end
            end
            if team.got == false then
                showEff = true
            end
            if showEff then
                G_addSp(cell,ccp(300*i-250,250),"ac_xnlh_bubble.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
                G_addSp(cell,ccp(300*i-250,260),"ac_xnlh_random.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
                G_addOneEff(cell,ccp(300*i-250,260),10,"ac_xnlh_bubbleEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.2})
                G_addOneEff(cell,ccp(300*i-140,175),10,"ac_xnlh_rewardEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},delay=0.2})
            end

            G_addSp(cell,ccp(300*i-140,40),"ac_xnlh_button.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
            local boxcfg = cfg.numrewardList[team.boxid]
            local type = boxcfg.giftType
            if type == 1 then
                local midx = boxcfg.rechargeCN
                if G_isGermony() == true then
                    midx = boxcfg.rechargeGem
                end
                local moneyNum,mType = G_getMoneyName(midx)
                G_addLb(cell,ccp(300*i-140,45),getlocal("ac_dybjj_lb1",{moneyNum,mType}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
            elseif type == 2 then
                G_addSp(cell,ccp(300*i-170,45),"IconGold.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
                G_addLb(cell,ccp(300*i-120,45),FormatNumber(boxcfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
            elseif type == 3 then
                G_addSp(cell,ccp(300*i-170,45),"newUI_resIcon_gold.png",{anchorCcp=ccp(0.5,0.5),scale=0.4,noTouch=true})
                G_addLb(cell,ccp(300*i-120,45),FormatNumber(boxcfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
            end

        end
    end
end

function acXnlhDialog:dispose()
    G_rp("public/acXnlh/acXnlh")
    G_rp("public/acXnlh/acXnlh2")
    acXnlhVoApi.mainDialog = nil
end
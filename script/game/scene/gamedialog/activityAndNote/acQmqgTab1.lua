acQmqgTab1 = {}
if acQmngyVoApi == nil then
    require("luascript/script/game/gamemodel/activity/acQmngyVoApi")
end

function acQmqgTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acQmqgTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acQmqgTab1:initTableView()
    local vo = acQmqgVoApi:getAcVo()
    local cfg = acQmqgVoApi:getCfg()
    local version = vo and vo.acCfg and vo.acCfg.version or 1

    self.bannerDi = G_addSp(self.bgLayer,ccp(G_SW,G_SH-280),acQmngyVoApi:getVersionSprite("ac_qmqg_bannerDi.png",version),{anchorCcp=ccp(1,0.5)})
    
    local des = getlocal("ac_qmqg_des_tab1")
    if vo.acCfg.version == 2 then
        des = getlocal("ac_qmqg_v2_des_tab1")
    end
    self.acDes = G_addWrapLb(self.bgLayer,ccp(485,G_SH-280),des,G_getLS(20,16),280,{anchorCcp=ccp(0.5,0.5)})

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    -- G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-170), 4, "ac_qmqg_info",{anchorCcp=ccp(0.5,0.5)})

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(0,20),self.layerNum,CCSizeMake(G_SW,G_SH-426),callFun,callFun2,220,#cfg.bagList)
    
end

function acQmqgTab1:tvHandler(cell,idx,cellH)
    local vo = acQmqgVoApi:getAcVo()
    local cfg = acQmqgVoApi:getCfg()
    local version = vo and vo.acCfg and vo.acCfg.version or 1

    local boxBg = acQmngyVoApi:getVersionSprite("ac_qmqg_boxBg"..(cfg.bagList[idx+1].bgColor-1)..".png",version)

    G_addSp(cell,ccp(G_SW/2,cellH/2),boxBg,{anchorCcp=ccp(0.5,0.5)})
    G_addSp(cell,ccp(100,140),acQmngyVoApi:getVersionSprite("ac_qmqg_boxDi"..(cfg.bagList[idx+1].bgColor-1)..".png",version),{anchorCcp=ccp(0.5,0.5),scale=1.5})
    local boxStr = acQmngyVoApi:getVersionSprite("ac_qmqg_box"..(idx+1)..".png",version)
    local box = G_addSp(cell,ccp(100,130),boxStr,{anchorCcp=ccp(0.5,0.5)})
    box:setScale(0.9)
    local bg2 = G_addSp(cell,ccp(G_SW/2,0),acQmngyVoApi:getVersionSprite("ac_qmqg_boxBgBtm.png",version),{anchorCcp=ccp(0.5,0)})
    bg2:setScaleX(34.6)
    local reward = FormatItem(cfg.bagList[idx+1].r,nil,true)
    local initX = G_SW-#reward*80
    for k,v in pairs(reward) do
        G_addItem(cell,self.layerNum,ccp(initX,160),70,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        initX = initX+80
    end

    local limit = cfg.bagList[idx+1].buyLimit0
    local curNum = 0
    if vo and vo.curNum then
        curNum = vo.curNum[idx+1]
    end
    G_addWrapLb(cell,ccp(20,70),getlocal("ac_qmqg_qfxg",{curNum,limit}),G_getLS(22,18),400,{anchorCcp=ccp(0,0.5)})

    local vipPic = G_addSp(cell, ccp(30,30), "vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
    local vipNum = cfg.bagList[idx+1].vipPointCN
    if G_isGermony()==true then
        vipNum = cfg.bagList[idx+1].vipPointDE
    end
    local vipNumLb = G_addLb(cell,ccp(60,30),""..vipNum,20,{anchorCcp=ccp(0,0.5)})

    G_addSp(cell,ccp(160,180),acQmngyVoApi:getVersionSprite("ac_qmqg_zkbg.png",version),{anchorCcp=ccp(0.5,0.5)})
    local zkLb = G_addLb(cell,ccp(160,190),getlocal("ac_qmqg_zk"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    local zkLb2 = G_addLb(cell,ccp(160,170),(cfg.bagList[idx+1].discount*100).."%",G_getLS(22,18),{anchorCcp=ccp(0.5,0.5)})
    zkLb:setRotation(-10)
    zkLb2:setRotation(-10)

    local moneyNum,mType
    if G_isGermony() == true then
        moneyNum,mType = G_getMoneyName(cfg.bagList[idx+1].chargeSectionDE)
    else
        moneyNum,mType = G_getMoneyName(cfg.bagList[idx+1].chargeSectionCN)
    end

    local buyFunc = function()
        if vo and vo.bagCount and vo.bagCount[idx+1]>0 then
            --买过，领取
            local lqFunc = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.qmqg then
                    acQmqgVoApi:updateData(sData.data.qmqg)
                    self.tv:reloadData()
                    self.parent:updateRp()
                end
                if ret == true and sData.data.qmqg.reward then
                    FormatItem2(sData.data.qmqg.reward,true,true)
                end
            end
            socketHelper:qmqg_bagReward(idx+1,lqFunc)
        else
            --购买
             if curNum == 0 then
                --限购次数没了
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qmqg_dqlbymw"),28)
            else
                local price = cfg.bagList[idx+1].chargeSectionCN
                if G_isGermony() == true then
                    price = cfg.bagList[idx+1].chargeSectionDE
                end
                local parStr = (zgmatchCfg.qmqg+price-1).."_"..(idx+1)
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                    socketHelper:qmqg_testCharge(parStr,callBack)
                    ----- 直购测试接口 --------
                else
                    G_gotoPay(price,parStr,self.layerNum)
                    -- if self.pIsG == true then
                    --     G_goZeroPay(cfg.giftList[self.curBox].price,parStr,self.layerNum)
                    -- else
                    --     vipVoApi:gotoRecharge_forZeroPay(cfg.giftList[self.curBox].price, parStr)
                    -- end
                    G_closeAllCommonDialog()
                end
            end
        end
       
    end
    local buyBtn,buyMenu,buyStr = G_addBtn(cell,self.layerNum,ccp(520,40),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"newUI_btn2.png","newUI_btn1.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.bagCount and vo.bagCount[idx+1] and vo.bagCount[idx+1]>0 then
        buyStr:setString(getlocal("daily_scene_get"))
    end
end

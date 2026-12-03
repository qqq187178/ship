acQmqgTab2 = {}
if acQmngyVoApi == nil then
    require("luascript/script/game/gamemodel/activity/acQmngyVoApi")
end

function acQmqgTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acQmqgTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acQmqgTab2:initTableView()
    local vo = acQmqgVoApi:getAcVo()
    local cfg = acQmqgVoApi:getCfg()
    local version = vo and vo.acCfg and vo.acCfg.version or 1

    self.bannerDi = G_addSp(self.bgLayer,ccp(G_SW,G_SH-280),acQmngyVoApi:getVersionSprite("ac_qmqg_bannerDi.png",version),{anchorCcp=ccp(1,0.5)})
    self.acDes = G_addWrapLb(self.bgLayer,ccp(485,G_SH-280),getlocal("ac_qmqg_des_tab2"),G_getLS(20,16),280,{anchorCcp=ccp(0.5,0.5)})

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
    self.tv = G_addTv(self.bgLayer,ccp(0,60),self.layerNum,CCSizeMake(G_SW,G_SH-466),callFun,callFun2,180,#cfg.taskList)
    -- G_addWrapLb(self.bgLayer,ccp(G_SW/2,30),getlocal("ac_qmqg_cscnlj"),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
end

function acQmqgTab2:tvHandler(cell,idx,cellH)
    local vo = acQmqgVoApi:getAcVo()
    local cfg = acQmqgVoApi:getCfg()
    local version = vo and vo.acCfg and vo.acCfg.version or 1
    G_addSp(cell,ccp(G_SW/2,cellH/2),acQmngyVoApi:getVersionSprite("ac_qmqg_taskBg"..(idx+1)..".png",version),{anchorCcp=ccp(0.5,0.5)})
    
    G_addWrapLb(cell,ccp(20,cellH-20),getlocal("ac_qmqg_gmrsdd",{cfg.taskList[idx+1].buyNum}),G_getLS(20,16),400,{anchorCcp=ccp(0,0.5)})
    local reward = FormatItem(cfg.taskList[idx+1].r)
    local initX = 60
    for k,v in pairs(reward) do
        local item = G_addItem(cell,self.layerNum,ccp(initX,80),70,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        if v.type=="p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
        initX = initX+80
    end

    local curNum = 0
    if vo and vo.taskList and vo.taskList[idx+1] then
        curNum = vo.taskList[idx+1][1]
    end

    local progressBg = acQmngyVoApi:getVersionSprite("ac_qmqg_progressBg.png",version)
    local progressBar = acQmngyVoApi:getVersionSprite("ac_qmqg_progress.png",version)
    G_addSp(cell,ccp(320,20),progressBg,{anchorCcp=ccp(0.5,0.5)})
    AddProgramTimer(cell,ccp(320,20),21,22,curNum.."/"..cfg.taskList[idx+1].buyNum,progressBg,progressBar,20,1,1,255,20,1)
    local progress = tolua.cast(cell:getChildByTag(21),"CCProgressTimer")
    progress:setPercentage(curNum/cfg.taskList[idx+1].buyNum*100)

    local lqFunc = function()
        if vo and vo.hasCz==true then
            local lqCallback = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.qmqg then
                    acQmqgVoApi:updateData(sData.data.qmqg)
                    self.tv:reloadData()
                    self.parent:updateRp()
                    G_dadian2("ac_qmqg_task"..(idx+1),1)
                end
                if ret == true and sData.data.qmqg.reward then
                    FormatItem2(sData.data.qmqg.reward,true,true)
                end
            end
            socketHelper:qmqg_taskReward(idx+1,lqCallback)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qmqg_wjxcz"),28)
        end
    end

    -- local lqBtn,lqMenu,lqLb = G_addBtn(cell,self.layerNum,ccp(530,85),getlocal("daily_scene_get"),"newUI_btn1.png","newUI_btn1.png",lqFunc,{anchorCcp=ccp(0.5,0.5)})
    if curNum<cfg.taskList[idx+1].buyNum then
        -- lqBtn:setEnabled(false)
        local lqBtn,lqMenu,lqLb = G_addBtn(cell,self.layerNum,ccp(530,85),getlocal("daily_scene_get"),"newUI_btn1.png","newUI_btn1.png",lqFunc,{anchorCcp=ccp(0.5,0.5)})
        lqBtn:setEnabled(false)
    else
        if vo and vo.taskList[idx+1][2] > 0 then
            local lqBtn,lqMenu,lqLb = G_addBtn(cell,self.layerNum,ccp(530,85),getlocal("daily_scene_get"),"newUI_btn3.png","newUI_btn3.png",lqFunc,{anchorCcp=ccp(0.5,0.5)})
            lqBtn:setEnabled(false)
            lqLb:setString(getlocal("activity_hadReward"))
        else
            -- lqBtn:setEnabled(true)
            local lqBtn,lqMenu,lqLb = G_addBtn(cell,self.layerNum,ccp(530,85),getlocal("daily_scene_get"),"newUI_btn3.png","newUI_btn3.png",lqFunc,{anchorCcp=ccp(0.5,0.5)})
        end
    end
end

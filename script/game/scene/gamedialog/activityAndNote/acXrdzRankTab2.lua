acXrdzRankTab2 = {}

function acXrdzRankTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
    
end

function acXrdzRankTab2:init(layerNum,parent) 
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acXrdzRankTab2:initTableView()
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()

    -- self.rankData = vo.yestRank
    self.rankData = {
        {
            pname="名字一共七个字",
            tx = "acZlcb_mrtx.png",
            gj = "acZlcb_mrgj.png",
            score = 10000,
            stage = 1,
            kuang = "acZlcb_mrgj.png",
        },
        {
            pname="名字一共七个字",
            tx = "acZlcb_mrtx.png",
            gj = "acZlcb_mrgj.png",
            score = 10000,
            stage = 1,
            kuang = "acZlcb_mrgj.png",
        },
        {
            pname="名字一共七个字",
            tx = "acZlcb_mrtx.png",
            gj = "acZlcb_mrgj.png",
            score = 10000,
            stage = 1,
            kuang = "acZlcb_mrgj.png",
        },
        {
            pname="名字一共七个字",
            tx = "acZlcb_mrtx.png",
            gj = "acZlcb_mrgj.png",
            score = 10000,
            stage = 1,
            kuang = "acZlcb_mrgj.png",
        },
        {
            pname="名字一共七个字",
            tx = "acZlcb_mrtx.png",
            gj = "acZlcb_mrgj.png",
            score = 10000,
            stage = 1,
            kuang = "acZlcb_mrgj.png",
        }
    }

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end

    self.tv = G_addTv(self.bgLayer,ccp(10,150),self.layerNum,CCSizeMake(620,G_SH-330),callfun,callfun2,120,#self.rankData,{anchorCcp=ccp(0,0)})

    G_addLb(self.bgLayer,ccp(30,120),getlocal("ac_yjxd_rank_myrank",{vo and vo.myYestRank or 0}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.bgLayer,ccp(30,80),getlocal("ac_yjxd_rank_myscore",{vo and vo.myYestScore or 0}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.bgLayer,ccp(30,40),getlocal("ac_yjxd_rank_bdygd"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local jlyl = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzRankRewardDialog"
        local openDialog=acXrdzRankRewardDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 720))
        sceneGame:addChild(sd,self.layerNum+1)  
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(360,80),getlocal("ac_ryml_tab1"),"newUI_btn4.png","newUI_btn4.png",jlyl,{anchorCcp=ccp(0.5,0.5)})

    -- local getR = function()
        
    -- end
    -- G_addBtn(self.bgLayer,self.layerNum,ccp(500,80),getlocal("daily_scene_get"),"newUI_btn4.png","newUI_btn4.png",getR,{anchorCcp=ccp(0.5,0.5)})
end

function acXrdzRankTab2:tvHandler(cell,idx,cellH)
    local data = self.rankData[idx+1]
    G_addLb(cell,ccp(40,60),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(240,60),data.pname,G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(480,60),getlocal("ac_xrdz_duanwei"..data.stage),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(560,60),data.score,G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
end
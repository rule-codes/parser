#if Map
    public import Map

    extension Map where Source: ~Copyable & ~Escapable, Target: ~Copyable {

        public enum Flat {}
    }
#endif
